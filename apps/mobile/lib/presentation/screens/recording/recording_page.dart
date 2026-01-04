import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../application/chunking/providers/chunk_selection_provider.dart';
import '../../../application/providers/audio_platform_provider.dart';
import '../../../application/providers/quran_providers.dart';
import '../../../application/providers/settings_providers.dart';
import '../../../core/constants/quran_constants.dart';
import '../../../domain/entities/ayah.dart';
import '../../../domain/entities/surah.dart';
import '../../../application/providers/repository_providers.dart';
import '../../../application/providers/recording_state_provider.dart';
import '../../../application/providers/recordings_providers.dart';
import '../../../domain/entities/recording.dart';
import '../../../domain/entities/recording_segment.dart';

enum AyahRecordingStatus { pending, recording, completed, skipped }

class RecordingPage extends ConsumerStatefulWidget {
  const RecordingPage({super.key});

  @override
  ConsumerState<RecordingPage> createState() => _RecordingPageState();
}

class _RecordingPageState extends ConsumerState<RecordingPage> {
  final Map<int, AyahRecordingStatus> _ayahStatuses = {};
  final Map<int, Duration> _ayahTimestamps = {};
  int _currentAyahIndex = 0; // index into _chunk
  Duration _elapsed = Duration.zero;
  bool _isRecording = false;
  bool _isPaused = false;

  Timer? _timer;
  String? _currentPath;

  // Per-ayah file paths captured as we record each ayah
  final Map<int, String> _ayahFilePaths = {};
  // Session directory for this recording run
  String? _sessionDir;

  List<Ayah> _chunk = const [];
  Surah? _surah;

  @override
  void initState() {
    super.initState();
    // chunk is loaded in build via providers; we start recording once loaded
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _ensureSessionDir() async {
    if (_sessionDir != null) return;
    final appDir = await getApplicationDocumentsDirectory();
    final recDir = Directory('${appDir.path}/recordings');
    if (!await recDir.exists()) {
      await recDir.create(recursive: true);
    }
    final ts = DateTime.now().millisecondsSinceEpoch;
    final session = Directory('${recDir.path}/session_$ts');
    if (!await session.exists()) {
      await session.create(recursive: true);
    }
    _sessionDir = session.path;
  }

  String _buildAyahFileName(int surah, int ayah, {String? suffix}) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    final suf = (suffix == null || suffix.trim().isEmpty) ? '' : '_${suffix.trim()}';
    return 's${s}_a${a}${suf}.m4a';
  }

  Future<String> _buildAyahFilePath(int surah, int ayah) async {
    await _ensureSessionDir();
    return '$_sessionDir/${_buildAyahFileName(surah, ayah)}';
  }

  String _appendSuffixToPath(String path, String suffix) {
    final file = File(path);
    final dir = file.parent.path;
    final name = file.uri.pathSegments.last;
    final dot = name.lastIndexOf('.');
    final base = dot >= 0 ? name.substring(0, dot) : name;
    final ext = dot >= 0 ? name.substring(dot) : '';
    return '$dir/${base}_$suffix$ext';
  }

  Future<void> _ensureStartRecording() async {
    if (_isRecording) return;
    final audio = ref.read(audioPlatformProvider);
    // Build per-ayah file path for current ayah
    final surahNumber = _surah?.number ?? 0;
    final ayahNumber = _chunk[_currentAyahIndex].ayahNumber;
    final path = await _buildAyahFilePath(surahNumber, ayahNumber);
    await audio.startRecording(path);
    setState(() {
      _currentPath = path;
      _isRecording = true;
      _isPaused = false;
      _elapsed = Duration.zero;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isRecording && !_isPaused) {
        setState(() => _elapsed += const Duration(seconds: 1));
      }
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Recording started')),
      );
    }
  }

  Future<void> _pauseOrResume() async {
    final audio = ref.read(audioPlatformProvider);
    setState(() {
      _isPaused = !_isPaused;
    });
    // Try platform pause/resume if available (Android implemented; iOS no-op)
    try {
      if (_isPaused) {
        await audio.pauseRecording();
      } else {
        await audio.resumeRecording();
      }
    } catch (_) {
      // Not implemented on platform; keep UI-only pause
    }
  }

  Future<void> _stopAndSave() async {
    final audio = ref.read(audioPlatformProvider);
    try {
      await audio.stopRecording();
    } catch (_) {
      // Platform may not implement stop; proceed to finalize locally
    }
    // Capture last ayah file path if any
    if (_currentPath != null) {
      _ayahFilePaths[_currentAyahIndex] = _currentPath!;
    }
    _timer?.cancel();
    setState(() {
      _isRecording = false;
      _isPaused = false;
    });
    // Publish last path for playback usage + persist to repository
    if (_currentPath != null) {
      ref.read(lastRecordingPathProvider.notifier).state = _sessionDir ?? _currentPath;

      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final startAyah = _chunk.isNotEmpty ? _chunk.first.ayahNumber : 1;
      final endAyah = _chunk.isNotEmpty ? _chunk.last.ayahNumber : _currentAyahIndex + 1;

      // Ask for optional recitation suffix and rename per-ayah files
      final suffix = await _askSuffix();
      await _applySuffixRename(suffix);

      // Build per-ayah recording segments (global ayah indices) so chunks can adapt later
      final List<RecordingSegment> segments = [];
      final prefix = QuranConstants.runtimePrefix();
      final sIdx = (_surah?.number ?? 1) - 1;
      final surahStartGlobal = prefix[sIdx] + 1;

      // Reconstruct ayah boundaries from timestamps; ensure monotonic growth
      Duration prev = Duration.zero;
      for (int i = 0; i < _chunk.length; i++) {
        // For non-final ayah, use recorded timestamp; for final, use total elapsed
        final isLast = i == _chunk.length - 1;
        Duration endTs = isLast ? _elapsed : (_ayahTimestamps[i] ?? prev);
        if (endTs < prev) endTs = prev;

        final ayahNum = _chunk[i].ayahNumber;
        final globalIndex = surahStartGlobal + (ayahNum - 1);
        segments.add(RecordingSegment(
          ayahIndex: globalIndex,
          order: i,
          startMs: prev.inMilliseconds,
          endMs: endTs.inMilliseconds,
          filePath: _ayahFilePaths[i],
        ));

        prev = endTs;
      }

      final rec = Recording(
        id: id,
        name: 'Surah ${_surah?.translitName ?? _surah?.number} [$startAyah-$endAyah]',
        createdAt: DateTime.now(),
        duration: _elapsed,
        localPath: _currentPath!,
        cloudUrl: null,
        isFavorite: false,
        isSynced: false,
        surahNumber: _surah?.number ?? 0,
        startAyah: startAyah,
        endAyah: endAyah,
        source: RecordingSource.microphone,
        segments: segments,
      );
      await ref.read(recordingRepositoryProvider).save(rec);
      // Refresh recordings list in UI
      ref.invalidate(recordingsListProvider);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recording saved')),
      );
      Navigator.pop(context);
    }
  }

  void _restartCurrentAyah() {
    _ayahTimestamps[_currentAyahIndex] = _elapsed;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Restarting Ayah ${_currentAyahIndex + 1}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _nextAyah() async {
    if (_chunk.isEmpty) return;
    final audio = ref.read(audioPlatformProvider);

    // Mark current ayah as completed and capture timestamp + file path
    _ayahStatuses[_currentAyahIndex] = AyahRecordingStatus.completed;
    _ayahTimestamps[_currentAyahIndex] = _elapsed;
    try {
      await audio.stopRecording();
    } catch (_) {}
    if (_currentPath != null) {
      _ayahFilePaths[_currentAyahIndex] = _currentPath!;
    }

    if (_currentAyahIndex < _chunk.length - 1) {
      setState(() {
        _currentAyahIndex++;
        _ayahStatuses[_currentAyahIndex] = AyahRecordingStatus.recording;
      });
      // Start next ayah recording
      final surahNumber = _surah?.number ?? 0;
      final nextAyahNumber = _chunk[_currentAyahIndex].ayahNumber;
      final nextPath = await _buildAyahFilePath(surahNumber, nextAyahNumber);
      await audio.startRecording(nextPath);
      setState(() {
        _currentPath = nextPath;
      });
      HapticFeedback.lightImpact();
    } else {
      _finishRecording();
    }
  }

  Future<void> _finishRecording() async {
    await _stopAndSave();
  }

  Future<String> _askSuffix() async {
    String input = '';
    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Recitation name (optional)'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'e.g., Hafs, Warsh, or leave empty',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('SKIP'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    input = (result ?? '').trim();
    if (input.isEmpty) {
      // Default to random number if nothing provided
      final rnd = Random();
      input = (1000 + rnd.nextInt(9000)).toString(); // 4-digit random
    }
    return input;
  }

  Future<void> _applySuffixRename(String suffix) async {
    // Rename all per-ayah files to include suffix, update map
    for (final entry in _ayahFilePaths.entries.toList()) {
      final oldPath = entry.value;
      final newPath = _appendSuffixToPath(oldPath, suffix);
      try {
        final file = File(oldPath);
        if (await file.exists()) {
          await file.rename(newPath);
          _ayahFilePaths[entry.key] = newPath;
          // If current path matches old one, update pointer
          if (_currentPath == oldPath) {
            _currentPath = newPath;
          }
        }
      } catch (_) {
        // If rename fails, keep old path
      }
    }
  }

  Future<bool> _onBackPressed() async {
    if (_isRecording) {
      final result = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cancel Recording?'),
          content: const Text('Your recording will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('CONTINUE'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('DISCARD'),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
            ),
          ],
        ),
      );
      if (result == true) {
        try {
          final audio = ref.read(audioPlatformProvider);
          await audio.stopRecording();
        } catch (_) {}
        _timer?.cancel();
        return true;
      }
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    // Load Surah and chunk
    final surahAsync = ref.watch(selectedSurahProvider);
    final displayMode = ref.watch(recordingDisplayModeProvider);
    final selection = ref.watch(chunkSelectionProvider).range;
    final (startAyahNum, endAyahNum) = ref.watch(chunkRangeProvider);

    return WillPopScope(
      onWillPop: _onBackPressed,
      child: Scaffold(
        body: SafeArea(
          child: surahAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error loading surah')),
            data: (surah) {
              _surah = surah;
              return FutureBuilder<List<Ayah>>(
                future: _loadChunkAyahs(surah, selection, startAyahNum, endAyahNum),
                builder: (ctx, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  _chunk = snap.data ?? const [];
                  if (_chunk.isEmpty) {
                    return const Center(child: Text('No ayat for recording'));
                  }
                  // initialize statuses on first build
                  _ayahStatuses.putIfAbsent(0, () => AyahRecordingStatus.recording);
                  // auto-start recording once chunk is ready
                  _ensureStartRecording();

                  return GestureDetector(
                    onTap: _pauseOrResume, // Tap anywhere to pause/resume
                    child: Column(
                      children: [
                        RecordingHeaderBar(
                          elapsed: _elapsed,
                          currentAyah: _currentAyahIndex + 1,
                          totalAyat: _chunk.length,
                          surahName: surah.translitName,
                          isRecording: _isRecording && !_isPaused,
                          isPaused: _isPaused,
                          onBack: () async {
                            if (await _onBackPressed()) {
                              if (!mounted) return;
                              Navigator.pop(context);
                            }
                          },
                        ),
                        Expanded(
                          child: Stack(
                            children: [
                              AyahDisplayPanel(
                                chunk: _chunk,
                                currentIndex: _currentAyahIndex,
                                displayMode: displayMode,
                                previewCount: 2,
                              ),
                              if (_isPaused)
                                _PauseOverlay(onResume: _pauseOrResume),
                            ],
                          ),
                        ),
                        ChunkProgressIndicator(
                          total: _chunk.length,
                          current: _currentAyahIndex,
                          statuses: _ayahStatuses,
                        ),
                        RecordingControlsBar(
                          onRestart: _restartCurrentAyah,
                          onNext: _nextAyah,
                          onStop: _stopAndSave,
                          canGoNext: _currentAyahIndex < _chunk.length - 1,
                          isRecording: _isRecording && !_isPaused,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<List<Ayah>> _loadChunkAyahs(
    Surah surah,
    dynamic selection,
    int startAyahNum,
    int endAyahNum,
  ) async {
    final repo = ref.read(quranRepositoryProvider);
    // If user selected explicit global range, map to surah if applicable. Otherwise use current chunk in surah.
    int start = startAyahNum;
    int end = endAyahNum;
    if (selection != null) {
      // selection is AyahRange with global indices; if global range aligns with current surah, clamp
      final prefix = QuranConstants.runtimePrefix();
      final sIdx = surah.number - 1;
      final surahStartGlobal = prefix[sIdx] + 1;
      final surahEndGlobal = prefix[sIdx + 1];
      start = (selection.start - surahStartGlobal + 1).clamp(1, surah.ayahCount);
      end = (selection.end - surahStartGlobal + 1).clamp(1, surah.ayahCount);
      if (start > end) {
        start = startAyahNum;
        end = endAyahNum;
      }
    }
    final result = await repo.getAyahsInRange(surah.number, start, end);
    return result.fold((l) => [], (r) => r);
  }
}

class RecordingHeaderBar extends StatelessWidget {
  final Duration elapsed;
  final int currentAyah;
  final int totalAyat;
  final String surahName;
  final bool isRecording;
  final bool isPaused;
  final Future<void> Function()? onBack;

  const RecordingHeaderBar({
    super.key,
    required this.elapsed,
    required this.currentAyah,
    required this.totalAyat,
    required this.surahName,
    required this.isRecording,
    required this.isPaused,
    this.onBack,
  });

  String _format(Duration d) {
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hh = d.inHours;
    if (hh > 0) {
      return '${hh.toString().padLeft(2, '0')}:$mm:$ss';
    }
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: isRecording ? Colors.red.shade50 : Colors.orange.shade50,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back',
            onPressed: onBack == null ? null : () { onBack!.call(); },
          ),
          const SizedBox(width: 4),
          _RecordingIndicator(isRecording: isRecording, isPaused: isPaused),
          const SizedBox(width: 8),
          Text(
            _format(elapsed),
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isRecording ? Colors.red.shade700 : Colors.orange.shade700,
            ),
          ),
          const Spacer(),
          Text(
            'Ayah $currentAyah of $totalAyat',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            surahName,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordingIndicator extends StatefulWidget {
  final bool isRecording;
  final bool isPaused;
  const _RecordingIndicator({required this.isRecording, required this.isPaused});

  @override
  State<_RecordingIndicator> createState() => _RecordingIndicatorState();
}

class _RecordingIndicatorState extends State<_RecordingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.6,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isRecording ? Colors.red : Colors.orange;
    return ScaleTransition(
      scale: _controller,
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: widget.isRecording
              ? [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
      ),
    );
  }
}

class AyahDisplayPanel extends StatelessWidget {
  final List<Ayah> chunk;
  final int currentIndex;
  final RecordingDisplayMode displayMode;
  final int previewCount;

  const AyahDisplayPanel({
    super.key,
    required this.chunk,
    required this.currentIndex,
    required this.displayMode,
    this.previewCount = 2,
  });

  @override
  Widget build(BuildContext context) {
    final prev = currentIndex > 0 ? chunk[currentIndex - 1] : null;
    final curr = chunk[currentIndex];
    final next = currentIndex + 1 < chunk.length ? chunk[currentIndex + 1] : null;
    final next2 = currentIndex + 2 < chunk.length ? chunk[currentIndex + 2] : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          if (prev != null)
            _AyahPreview(
              ayah: prev,
              displayMode: displayMode,
              opacity: 0.4,
              label: 'PREVIOUS',
            ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          _CurrentAyahDisplay(ayah: curr, displayMode: displayMode),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          if (next != null)
            _AyahPreview(
              ayah: next,
              displayMode: displayMode,
              opacity: 0.5,
              label: 'NEXT',
            ),
          if (previewCount >= 2 && next2 != null)
            _AyahPreview(
              ayah: next2,
              displayMode: displayMode,
              opacity: 0.4,
              label: null,
            ),
          if (currentIndex + previewCount < chunk.length - 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '+${chunk.length - currentIndex - previewCount - 1} more',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

extension _ArabicNumeral on int {
  String toArabicNumeral() {
    const digits = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
    final s = toString();
    return s.split('').map((c) => digits[int.parse(c)]).join();
  }
}

class _CurrentAyahDisplay extends StatelessWidget {
  final Ayah ayah;
  final RecordingDisplayMode displayMode;

  const _CurrentAyahDisplay({required this.ayah, required this.displayMode});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          if (displayMode != RecordingDisplayMode.transliterationOnly)
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                '${ayah.arabicText} ﴿${ayah.ayahNumber.toArabicNumeral()}﴾',
                textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    height: 1.8,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
              ),
            ),
          if (displayMode == RecordingDisplayMode.both)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(),
            ),
          if (displayMode != RecordingDisplayMode.arabicOnly)
            Text(
              ayah.transliteration,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: displayMode == RecordingDisplayMode.transliterationOnly ? 24 : 18,
                fontStyle: FontStyle.italic,
                color: displayMode == RecordingDisplayMode.transliterationOnly
                    ? Theme.of(context).textTheme.bodyLarge?.color
                    : Colors.grey.shade600,
                height: 1.5,
              ),
            ),
        ],
      ),
    );
  }
}

class _AyahPreview extends StatelessWidget {
  final Ayah ayah;
  final RecordingDisplayMode displayMode;
  final double opacity;
  final String? label;

  const _AyahPreview({
    required this.ayah,
    required this.displayMode,
    required this.opacity,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Column(
          children: [
            if (label != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  label!,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade400,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            if (displayMode != RecordingDisplayMode.transliterationOnly)
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  '${ayah.arabicText} ﴿${ayah.ayahNumber.toArabicNumeral()}﴾',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.6,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            if (displayMode == RecordingDisplayMode.transliterationOnly)
              Text(
                ayah.transliteration,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ChunkProgressIndicator extends StatelessWidget {
  final int total;
  final int current;
  final Map<int, AyahRecordingStatus> statuses;

  const ChunkProgressIndicator({
    super.key,
    required this.total,
    required this.current,
    required this.statuses,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor(AyahRecordingStatus status, bool isCurrent) {
      switch (status) {
        case AyahRecordingStatus.completed:
          return Colors.green;
        case AyahRecordingStatus.recording:
          return Colors.red;
        case AyahRecordingStatus.pending:
        case AyahRecordingStatus.skipped:
        default:
          return isCurrent
              ? Theme.of(context).primaryColor.withOpacity(0.3)
              : Colors.grey.shade300;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(total, (index) {
          final status = statuses[index] ?? AyahRecordingStatus.pending;
          final isCurrent = index == current;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isCurrent ? 16 : 10,
                  height: isCurrent ? 16 : 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor(status, isCurrent),
                    border: isCurrent
                        ? Border.all(
                            color: Theme.of(context).primaryColor,
                            width: 2,
                          )
                        : null,
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: Theme.of(context).primaryColor.withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: status == AyahRecordingStatus.completed
                      ? const Icon(Icons.check, size: 8, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 4),
                Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isCurrent
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class RecordingControlsBar extends StatelessWidget {
  final VoidCallback onRestart;
  final VoidCallback onNext;
  final VoidCallback onStop;
  final bool canGoNext;
  final bool isRecording;

  const RecordingControlsBar({
    super.key,
    required this.onRestart,
    required this.onNext,
    required this.onStop,
    required this.canGoNext,
    required this.isRecording,
  });

  @override
  Widget build(BuildContext context) {
    Widget controlButton({
      required IconData icon,
      required String label,
      required VoidCallback onPressed,
      required _ControlButtonStyle style,
      String? tooltip,
    }) {
      Color backgroundColor;
      Color foregroundColor;

      switch (style) {
        case _ControlButtonStyle.primary:
          backgroundColor = Theme.of(context).primaryColor;
          foregroundColor = Colors.white;
          break;
        case _ControlButtonStyle.secondary:
          backgroundColor = Colors.grey.shade200;
          foregroundColor = Colors.grey.shade700;
          break;
        case _ControlButtonStyle.danger:
          backgroundColor = Colors.red.shade100;
          foregroundColor = Colors.red.shade700;
          break;
      }

      return Tooltip(
        message: tooltip ?? label,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            minimumSize: const Size(110, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                controlButton(
                  icon: Icons.refresh,
                  label: 'RESTART',
                  onPressed: onRestart,
                  style: _ControlButtonStyle.secondary,
                  tooltip: 'Re-record current ayah',
                ),
                controlButton(
                  icon: Icons.arrow_forward,
                  label: canGoNext ? 'NEXT' : 'FINISH',
                  onPressed: onNext,
                  style: _ControlButtonStyle.primary,
                  tooltip: canGoNext ? 'Move to next ayah' : 'Complete recording',
                ),
                controlButton(
                  icon: Icons.stop,
                  label: 'STOP',
                  onPressed: onStop,
                  style: _ControlButtonStyle.danger,
                  tooltip: 'Stop and save recording',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tap anywhere on screen to ${isRecording ? 'pause' : 'resume'}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ControlButtonStyle { primary, secondary, danger }

class _PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  const _PauseOverlay({required this.onResume});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.pause_circle_outline,
                size: 80,
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              const Text(
                'PAUSED',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onResume,
                icon: const Icon(Icons.play_arrow),
                label: const Text('RESUME'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  minimumSize: const Size(160, 56),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
