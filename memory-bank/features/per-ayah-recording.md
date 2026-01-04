# Per-Ayah Segmented Recording

Status: Implemented (Android), UI complete; iOS parity pending

## Overview
Recording now happens ayah-by-ayah within a selected chunk. The UI presents one continuous session from the start ayah to the end ayah, but under the hood the app starts/stops a native recording at each ayah boundary, saving a separate audio file per ayah.

At Finish, the user is prompted for an optional recitation name to append as a suffix to all ayah files. If left empty, a random 4-digit number is used.

## UX Behavior
- Start: Begin recording the current ayah to its own file.
- Next: Stop current ayah, store its file path, start a new file for the next ayah.
- Finish/Stop: Stop current ayah, prompt for optional recitation name, rename all ayah files to include suffix, save session.
- UI shows:
  - Timer counting the whole session duration.
  - Current ayah content display.
  - Progress indicators for ayat in the selected chunk.
  - Controls: Restart ayah, Next/Finish, Stop.

## Directory Layout
```
Documents/recordings/
  session_{timestamp}/
    s{surah(3d)}_a{ayah(3d)}_{suffix}.m4a
    e.g., s002_a255_Hafs.m4a or s002_a255_4821.m4a
```

## File Naming
- While recording: s{surah(3d)}_a{ayah(3d)}.m4a
- After Finish (suffix applied):
  - s{surah(3d)}_a{ayah(3d)}_{suffix}.m4a
- Suffix = user provided name (e.g., Hafs, Warsh) or 4-digit random if omitted

## Platform Channel Contract (no API changes required)
- startRecording(filePath): Called per ayah with a new file path
- stopRecording(): Called on ayah boundary and at finish
- pauseRecording()/resumeRecording(): Best-effort (Android supports; iOS TBD)

Android implementation (MediaRecorder) already supports repeated start/stop calls.

## Data Model Impact
- RecordingSegment
  - Added: `filePath` (String?) to store the per-ayah audio file path.
  - Existing timing fields (startMs/endMs) retained for visualization.

- Recording
  - segments[i].filePath populated with the ayah file path.
  - localPath remains the last ayah file path; session directory stored via lastRecordingPathProvider for convenience.

## Code Touch Points
- Presentation:
  - apps/mobile/lib/presentation/screens/recording/recording_page.dart
    - Orchestrates per-ayah start/stop and file naming
    - Tracks `_ayahFilePaths` and applies suffix renaming at finish
- Domain:
  - apps/mobile/lib/domain/entities/recording_segment.dart
    - Added `filePath` property
- Android Native:
  - apps/mobile/android/app/src/main/kotlin/com/quranahifz/recording/AudioRecorder.kt
  - apps/mobile/android/app/src/main/kotlin/com/quranahifz/AudioEnginePlugin.kt
    - No API change; start/stop works per ayah

## UI Update: Next Chunk Button
- apps/mobile/lib/presentation/widgets/top_bar/chunk_navigator.dart
  - Non-compact: OutlinedButton with left icon "keyboard_double_arrow_left"
  - Label format: `<< end-start`
  - Green border (OutlinedButton side: BorderSide(color: Colors.green, width: 2))

## Edge Cases and Notes
- If renaming fails for a specific ayah file, the original path is kept in segments; suffix might be partially applied. This is acceptable for MVP and can be revisited.
- Restart Current Ayah currently updates timing markers; future enhancement could re-record the ayah file explicitly.
- On iOS, ensure parity:
  - Implement startRecording(filePath)/stopRecording in Swift recorder with AVAudioRecorder/AVAudioEngine.
  - Configure AVAudioSession for `.playback` or `.record` as needed and background mode.

## Testing Guidance
- Unit:
  - File naming: ensure zero-padded surah/ayah and suffix formatting.
  - Suffix default generation (random 4-digit) when input is empty.
- Widget:
  - RecordingPage progression: statuses update, Next transitions recording, Finish prompts for suffix.
- Integration:
  - Android emulator/device: confirm per-ayah files created and renamed on Finish.
  - Playback later can leverage segments[i].filePath.

## Follow-ups
- Implement iOS native recorder parity.
- Expose ayah-level playback controls that use `segments[i].filePath`.
- Persist session directory reference explicitly if needed by repository/database.
