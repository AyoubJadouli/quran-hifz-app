# System Patterns

## High-Level Architecture

### Clean Architecture Layers
```
┌─────────────────────────────────────────────┐
│         Presentation Layer                  │
│    (UI, Screens, Widgets, Theme)           │
└────────────┬────────────────────────────────┘
             │ depends on
┌────────────▼────────────────────────────────┐
│        Application Layer                    │
│  (Use Cases, State Management, Providers)  │
└────────────┬────────────────────────────────┘
             │ depends on
┌────────────▼────────────────────────────────┐
│          Domain Layer                       │
│ (Entities, Value Objects, Services,        │
│  Repository Interfaces - Pure Dart)         │
└────────────▲────────────────────────────────┘
             │ implements
┌────────────┴────────────────────────────────┐
│      Core Infrastructure Layer              │
│  (Database, Network, Platform Channels,    │
│   Repository Implementations)               │
└─────────────────────────────────────────────┘
```

**Dependency Rule**: Dependencies point INWARD
- Presentation → Application → Domain
- Core implements Domain interfaces
- Domain has NO external dependencies

## Data Model

### Core Entities

#### Ayah (Verse)
```dart
class Ayah {
  final int surahNumber;   // 1-114
  final int ayahNumber;    // Position in surah
  final int globalIndex;   // 1-6236 (unique identifier)
  final String arabicText;
  final String? transliteration;
  final int revelationOrder; // For Tartib al-Nuzul
}
```

#### Chunk (Memorization Unit)
```dart
class Chunk {
  final String id;
  final int startVerse;    // Global index
  final int endVerse;      // Global index (inclusive)
  final ChunkStrategy strategy; // How it was created
  final ChunkStatus status; // NotStarted, InProgress, Passed
  final List<Recording> recordings;
  final DateTime createdAt;
  final DateTime? passedAt;
}
```

**Constraint**: `endVerse >= startVerse` (minimum 1 ayah)

#### Recording (Take)
```dart
class Recording {
  final String id;
  final String chunkId;
  final String localFilePath;
  final String? cloudUrl;
  final Duration duration;
  final DateTime recordedAt;
  final bool isSynced;
  final AudioMetadata metadata; // Format, bitrate, etc.
}
```

#### ReviewEvent (SRS Tracking)
```dart
class ReviewEvent {
  final String id;
  final String chunkId;
  final DateTime reviewedAt;
  final ReviewOutcome outcome; // Perfect, Good, Struggled, Failed
  final Duration timeSpent;
  final int repetitionCount; // How many times played
}
```

#### UserSettings
```dart
class UserSettings {
  final RepetitionConfig repetition;
  final AudioEffectPreset effects;
  final double playbackSpeed;
  final ChunkStrategy preferredStrategy;
  final DailyGoal goals;
}
```

#### ProgressStats
```dart
class ProgressStats {
  final int totalAyatMemorized;
  final int totalChunksCompleted;
  final double averageAyatPerDay;
  final Duration totalListeningTime;
  final DateTime estimatedCompletionDate;
  final Map<int, ChunkStatus> chunkStatuses;
}
```

## Audio Pipeline

### Recording Flow
```
User Action → Platform Channel → Native Recorder
                                      ↓
                              Audio File (AAC/MP3)
                                      ↓
                              Local Storage
                                      ↓
                         Metadata saved to DB
                                      ↓
                        (Optional) Cloud Upload
```

#### Per-Ayah Segmented Recording (Pattern)

Overview
- Each ayah within a selected chunk is recorded to its own audio file.
- The UI shows a single continuous session across the chunk, but recording is stopped/started at ayah boundaries.
- After Finish, user is prompted for an optional recitation name; if empty, a random 4-digit suffix is used. All ayah files are renamed to include this suffix.

Directory Layout
```
Documents/recordings/
  session_{timestamp}/
    s{surah(3d)}_a{ayah(3d)}_{suffix}.m4a
    e.g., s002_a255_Hafs.m4a or s002_a255_4821.m4a
```

File Naming
- Base: s{surah(3d)}_a{ayah(3d)}.m4a during capture
- Final on finish: s{surah(3d)}_a{ayah(3d)}_{suffix}.m4a
- Suffix = user input OR 4-digit random default

Data Mapping
- Recording.segments[i].filePath points to the ayah audio file for the i-th segment.
- Timing fields (startMs/endMs) remain for future waveform/visualization needs.

Clean Architecture Placement
- Presentation layer (RecordingPage) orchestrates UI and per-ayah start/stop.
- Application layer can encapsulate reusable logic (future refactor: use case to compute filenames/session dir).
- Domain layer remains pure; entities extended with an optional filePath on RecordingSegment.
- Core layer implements platform channels only; no business logic.

Platform Channel Contract (Mobile)
- startRecording(filePath) invoked for each ayah.
- stopRecording() on ayah boundary and at finish.
- Android implementation already supports repeated start/stop calls (MediaRecorder).
- iOS to implement matching start/stop behavior in parity work.

### Playback Flow
```
User Action → Use Case → Repository → Get Recording
                              ↓
                        Platform Channel
                              ↓
                    Native Audio Engine
                              ↓
            ┌─────────────────┴─────────────────┐
            │                                   │
       Apply Effects                    Apply Repetition
    (Reverb, EQ, Compression)        (Verse N × Chunk M)
            │                                   │
            └─────────────────┬─────────────────┘
                              ↓
                    Mix with Ambient Audio
                              ↓
                         Output Stream
                              ↓
                      Device Speakers/Headphones
```

### Effect Chain
```
Input Audio → Voice Isolation → EQ → Compression → Reverb → Ambient Mixer → Output
```

## Chunking Strategies

### Interface
```dart
abstract class ChunkingStrategy {
  List<Chunk> generateChunks(ChunkingConfig config);
  bool validate(Chunk chunk);
}
```

### Implementations

1. **TraditionalChunking**
   - Uses Juz/Hizb/Rub'/Thumn divisions
   - Predefined boundaries
   - 60 Hizb total (30 Juz × 2)

2. **RevelationOrderChunking**
   - Based on chronological revelation
   - First revealed (Al-Alaq 96) → Last (An-Nasr 110)
   - Maintains complete ayat

3. **CustomChunking**
   - User defines start/end verses
   - Validates ayah atomicity
   - Flexible boundaries

4. **SurahChunking**
   - One complete surah = one chunk
   - Subdivides long surahs
   - Respects surah boundaries

## Spaced Repetition System (SRS)

### Algorithm: Modified SM-2
```dart
class SrsScheduler {
  DateTime calculateNextReview(ReviewEvent event, Chunk chunk) {
    // Based on:
    // - Review outcome (Perfect → longer interval)
    // - Previous reviews count
    // - User's historical performance
  }
  
  double calculateRetentionScore(Chunk chunk) {
    // Predicts likelihood of recall
    // Based on time since last review + review history
  }
}
```

### Review Intervals
- New chunk: Review after 1 day
- Good recall: Multiply interval by 2.5
- Struggled: Multiply interval by 1.3
- Failed: Reset to 1 day

## State Management (Riverpod)

### Provider Hierarchy
```dart
// Repository providers (Core layer)
final recordingRepositoryProvider = Provider<RecordingRepository>(...);
final chunkRepositoryProvider = Provider<ChunkRepository>(...);

// Use case providers (Application layer)
final startPlaybackProvider = Provider<StartPlayback>(...);
final recordChunkProvider = Provider<RecordChunk>(...);

// State providers (Application layer)
final playbackStateProvider = StateNotifierProvider<PlaybackState>(...);
final currentChunkProvider = StateProvider<Chunk?>(...);
final audioEffectsProvider = StateNotifierProvider<AudioEffects>(...);

// UI providers (Presentation layer)
final chunkListProvider = FutureProvider<List<Chunk>>(...);
final progressStatsProvider = FutureProvider<ProgressStats>(...);
```

### State Flow
```
User Interaction (UI)
        ↓
ConsumerWidget reads Provider
        ↓
Provider triggers Use Case
        ↓
Use Case orchestrates Domain Services
        ↓
Domain Services operate on Entities
        ↓
Repository persists changes
        ↓
Provider notifies listeners
        ↓
UI rebuilds with new state
```

## Sync Strategy

### Local-First Architecture
- All operations work offline
- Sync happens in background
- Conflict resolution: last-write-wins

### Sync Process
```
1. User Action → Save Locally
2. Mark as "needs sync"
3. Background worker checks connectivity
4. Upload to cloud (with retry on failure)
5. Update sync status
6. Clean up old local files (optional)
```

### Conflict Resolution
- Recordings: Keep both versions (user chooses)
- Settings: Last update wins
- Progress: Merge (max values)

## Background Playback

### Android - Foreground Service
```
App → Service Intent → Foreground Service
                              ↓
                       Media Session
                              ↓
                       Notification
                              ↓
                    Lock Screen Controls
```

### iOS - Audio Session
```
App → AVAudioSession.playback → Background Audio
                                        ↓
                                Remote Command Center
                                        ↓
                                Control Center Controls
```

## Performance Patterns

### Lazy Loading
- Load chunks on demand (not all 6236 ayat upfront)
- Paginate chunk lists
- Cache frequently accessed data

### Memory Management
- Dispose providers with .autoDispose
- Release audio resources when not playing
- Compress recordings (AAC, not WAV)

### Battery Optimization
- Efficient wake locks (only during playback)
- Batch sync operations
- Throttle analytics updates

## Error Handling

### Domain Exceptions
```dart
// Custom exceptions for business logic
class ChunkValidationException implements Exception
class RecordingNotFoundException implements Exception
class PlaybackException implements Exception
```

### UI Error Display
```dart
// Graceful degradation
AsyncValue.when(
  data: (data) => SuccessWidget(data),
  loading: () => LoadingWidget(),
  error: (err, stack) => ErrorWidget(err),
)
```

## Testing Strategy

### Unit Tests (Domain)
- Test pure business logic
- No mocking needed
- Fast execution

### Integration Tests (Use Cases)
- Mock repositories
- Test orchestration logic
- Verify state transitions

### Widget Tests (UI)
- Test user interactions
- Verify UI state updates
- Golden tests for visual regression

### E2E Tests (Critical Flows)
- Full memorization flow
- Sync process
- Background playback

## Critical Implementation Paths

### Path 1: Record → Store → Play
1. User taps record button
2. Platform channel → Native recorder starts
3. User taps stop
4. Audio file saved to local storage
5. Recording metadata saved to database
6. User can play back immediately

### Path 2: Multi-Chunk Sequential Playback
1. User selects multiple chunks
2. Chunks sorted in Quranic order
3. For each chunk:
   - For each verse in chunk:
     - Play verse N times (verse repetition)
   - Repeat chunk M times (chunk repetition)
4. Move to next chunk

### Path 3: Cloud Sync
1. Recording created locally
2. Background job detects unsync'd recordings
3. Request signed upload URL from backend
4. Upload file to cloud storage
5. Update recording with cloud URL
6. Mark as synced

## Known Patterns to Avoid

❌ **Don't**: Put business logic in widgets
✅ **Do**: Keep logic in domain/application layers

❌ **Don't**: Access database directly from UI
✅ **Do**: Use repository pattern

❌ **Don't**: Create providers in build method
✅ **Do**: Define providers at top level

❌ **Don't**: Ignore platform differences
✅ **Do**: Test on both iOS and Android

## Architecture Evolution

### Current (MVP)
- Local-only storage
- Basic chunking
- Simple playback

### Phase 2
- Cloud sync
- Advanced audio effects
- SRS scheduling

### Phase 3
- Tafsir integration
- Social sharing
- Advanced analytics

## References
- Clean Architecture: memory-bank/adr/0002-clean-architecture.md
- Audio Strategy: memory-bank/features/audio-pipeline.md
- State Management: memory-bank/adr/0003-riverpod-state-management.md
