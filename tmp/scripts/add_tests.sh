#!/usr/bin/env bash
set -euo pipefail

echo "Adding unit and widget tests..."

# Unit: Domain - AyahRange
mkdir -p apps/mobile/test/unit/domain/value_objects
cat > apps/mobile/test/unit/domain/value_objects/ayah_range_test.dart <<'EOF'
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_hifz_mobile/domain/value_objects/ayah_range.dart';

void main() {
  group('AyahRange', () {
    test('creates valid range', () {
      final r = AyahRange.create(1, 7);
      expect(r.start, 1);
      expect(r.end, 7);
    });

    test('throws on end < start', () {
      expect(() => AyahRange.create(10, 5), throwsArgumentError);
    });

    test('throws on out of bounds low', () {
      expect(() => AyahRange.create(0, 7), throwsArgumentError);
    });

    test('throws on out of bounds high', () {
      expect(() => AyahRange.create(1, 7000), throwsArgumentError);
    });
  });
}
EOF

# Unit: Application - Playback provider initial state and actions (using provider override)
mkdir -p apps/mobile/test/unit/application/audio
cat > apps/mobile/test/unit/application/audio/playback_provider_test.dart <<'EOF'
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_hifz_mobile/application/audio/providers/playback_provider.dart';
import 'package:quran_hifz_mobile/core/audio/audio_platform.dart';

class _FakeAudioPlatform extends AudioPlatform {
  final _controller = StreamController<PlaybackState>.broadcast();
  @override
  Stream<PlaybackState> get playbackState => _controller.stream;

  Future<void> emit(bool isPlaying, int ms) async {
    _controller.add(PlaybackState(isPlaying: isPlaying, position: Duration(milliseconds: ms)));
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }

  @override
  Future<void> startPlayback(String filePath, PlaybackConfig config) async {
    await emit(true, 0);
  }

  @override
  Future<void> pause() async {
    await emit(false, 0);
  }

  @override
  Future<void> resume() async {
    await emit(true, 500);
  }

  @override
  Future<void> stop() async {
    await emit(false, 0);
  }
}

void main() {
  test('Playback initial state and transitions', () async {
    final fake = _FakeAudioPlatform();

    final container = ProviderContainer(
      overrides: [
        audioPlatformProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(playbackProvider.notifier);

    // Initial state
    expect(container.read(playbackProvider).isPlaying, false);
    expect(container.read(playbackProvider).position, Duration.zero);

    // Start
    await notifier.start('/tmp/fake.m4a');
    expect(container.read(playbackProvider).isPlaying, true);

    // Pause
    await notifier.pause();
    expect(container.read(playbackProvider).isPlaying, false);

    // Resume
    await notifier.resume();
    expect(container.read(playbackProvider).isPlaying, true);

    // Stop
    await notifier.stop();
    expect(container.read(playbackProvider).isPlaying, false);
  });
}
EOF

# Widget: Presentation - Home screen smoke and navigation
mkdir -p apps/mobile/test/widget/presentation/screens/home
cat > apps/mobile/test/widget/presentation/screens/home/home_screen_test.dart <<'EOF'
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_hifz_mobile/presentation/routes/app_router.dart';
import 'package:quran_hifz_mobile/presentation/screens/home/home_screen.dart';
import 'package:quran_hifz_mobile/presentation/screens/recording/recording_screen.dart';
import 'package:quran_hifz_mobile/presentation/screens/playback/playback_screen.dart';
import 'package:quran_hifz_mobile/presentation/screens/settings/settings_screen.dart';
import 'package:quran_hifz_mobile/presentation/screens/progress/progress_screen.dart';

Widget _app(Widget home) {
  return ProviderScope(
    child: MaterialApp(
      routes: AppRoutes.routes(),
      home: home,
    ),
  );
}

void main() {
  testWidgets('HomeScreen shows menu and navigates', (tester) async {
    await tester.pumpWidget(_app(const HomeScreen()));

    expect(find.text('Quran Hifz'), findsOneWidget);
    expect(find.text('Recording'), findsOneWidget);
    expect(find.text('Playback'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Navigate to Recording
    await tester.tap(find.text('Recording'));
    await tester.pumpAndSettle();
    expect(find.byType(RecordingScreen), findsOneWidget);

    // Navigate back and to Playback
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playback'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaybackScreen), findsOneWidget);

    // Navigate to Settings
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    // Navigate to Progress
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressScreen), findsOneWidget);
  });
}
EOF

echo "Tests added:"
echo " - apps/mobile/test/unit/domain/value_objects/ayah_range_test.dart"
echo " - apps/mobile/test/unit/application/audio/playback_provider_test.dart"
echo " - apps/mobile/test/widget/presentation/screens/home/home_screen_test.dart"
