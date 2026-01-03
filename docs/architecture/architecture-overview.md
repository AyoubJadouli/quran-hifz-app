# Quran Hifz App — Architecture Overview

This document summarizes the system architecture of the Quran Memorization App (Hifz through Passive Listening), aligning with the Clean Architecture guidelines and project rules under .clinerules/. It is the living “source of truth” for how the system is organized and how data flows through it.

Contents
- Goals and constraints
- Simplest ASCII schema (Clean Architecture)
- Context diagram (system-level)
- Containers and layers (mobile + backend)
- Component/module mapping
- Key sequences (Recording, Playback, Sync)
- Core domain data model
- Cross-cutting concerns (testing, security, performance)
- References

---

Goals and Constraints
- Passive memorization: continuous playback of the user’s own recitations
- Clean Architecture with strict layer boundaries
- Offline-first mobile app; background playback is critical
- Privacy-critical: recordings are highly sensitive data
- Cross-platform audio via platform channels (Kotlin/Swift)
- Backend API for sync and cloud features (FastAPI, PostgreSQL, S3-compatible storage)

---

Simplest Architecture (ASCII Schema)

+---------------------------+
|       Presentation        |  UI only (Flutter widgets/screens)
+-------------+-------------+
              |
              v
+-------------+-------------+
|        Application         |  Use cases + state (Riverpod)
+-------------+-------------+
              |
              v
+-------------+-------------+
|          Domain           |  Entities, value objects, services,
|      (Pure Dart only)     |  repository interfaces
+-------------^-------------+
              |
              ^
+-------------+-------------+
|  Core / Infrastructure     |  Drift DB, Dio HTTP, SecureStorage,
|  (Implements Repos)        |  Platform Channels (Kotlin/Swift)
+---------------------------+

Dependency rule: Outward layers depend on inward ones. Core implements Domain repository interfaces; Domain has no external deps.

---

System Context (Mermaid)

```mermaid
flowchart LR
  user((User))
  app[Flutter Mobile App]
  api[FastAPI Backend API]
  auth[Google OAuth 2.0]
  db[(PostgreSQL)]
  obj[(S3-compatible Object Storage)]

  user -->|listen/record| app
  app <--> |HTTPS JSON| api
  app --> |OAuth sign-in| auth
  api --> db
  api --> obj
```

---

Mobile App Containers & Layers (Mermaid)

```mermaid
flowchart TB
  UI[Presentation]
  APP[Application]
  DOM[Domain]
  CORE[Core / Infrastructure]

  UI --> APP
  APP --> DOM
  CORE --> DOM
```

Notes
- Presentation depends on Application; Application depends on Domain.
- Core implements RepoPorts (Domain interfaces) and is injected inward.
- Audio engine is accessed via platform channels for playback/recording and effects.

---

Backend Containers (Mermaid)

```mermaid
flowchart LR
  subgraph Backend
    direction TB
    Routes[api/v1 Routes]
    Schemas[Pydantic Schemas]
    Services[Business Services]
    Models[SQLAlchemy Models]
    CoreCfg[Core: Config/Security/Auth]
  end

  DB[(PostgreSQL)]
  OBJ[(S3-compatible Storage)]

  Routes --> Services
  Routes --> Schemas
  Services --> Models
  Services --> DB
  Services --> OBJ
```

---

Clean Architecture Dependency Rule (Mermaid)

```mermaid
flowchart TB
  P[Presentation] --> A[Application]
  A --> D[Domain]
  I[(Core/Infrastructure)] --> D
  classDef dom fill:#FFF9C4,stroke:#333,color:#111;
  class D dom;
```

---

Component/Module Mapping

Mobile (as designed; folders under apps/mobile/lib)
- presentation/
  - screens/, widgets/, theme/
  - GoRouter for navigation, ConsumerWidget for Riverpod
- application/
  - feature-scoped directories (audio/, chunking/, progress/)
  - use_cases/ — single-responsibility actions (e.g., start_playback.dart)
  - providers/ — Riverpod providers and AsyncValue patterns
- domain/
  - entities/ — Ayah, Chunk, Recording, ReviewEvent, UserSettings, ProgressStats
  - value_objects/ — e.g., AyahRange, RepetitionConfig
  - services/ — pure business logic (SRS scheduler, chunking strategies)
  - repositories/ — interfaces only (e.g., RecordingRepository)
- core/
  - audio/ — platform interface to native engines + event streams
  - storage/ — Drift DAOs, mappers to/from domain
  - network/ — Dio client, interceptors, DTO mappers
  - repository implementations — implement domain repository interfaces

Backend (services/api/src)
- api/v1/ — route handlers
- core/ — configuration, security (JWT, OAuth), database wiring
- models/ — SQLAlchemy ORM entities
- schemas/ — Pydantic DTOs, request/response contracts
- services/ — application logic (signed URLs, sync, stats)
- tests/ — unit/integration tests

---

Key Sequences

1) Recording Flow (Mermaid)
```mermaid
sequenceDiagram
  participant U as User
  participant UI as Flutter UI
  participant UC as RecordChunk UseCase
  participant AR as AudioPlatform
  participant RR as RecordingRepo
  participant DB as Database

  U->>UI: Tap Record
  UI->>UC: startRecording(chunkId)
  UC->>AR: start
  U->>UI: Tap Stop
  UI->>UC: stopRecording
  UC->>AR: stop
  AR-->>UC: filePath, metadata
  UC->>RR: save(filePath, metadata)
  RR->>DB: insert
  DB-->>RR: id
  RR-->>UC: saved
  UI-->>U: Saved
```

2) Playback Flow (Mermaid)
```mermaid
sequenceDiagram
  participant U as User
  participant UI as Flutter UI
  participant UC as Start Playback Use Case
  participant RR as Recording Repository
  participant AE as Audio Engine Platform
  participant EV as Playback State Stream

  U->>UI: Tap Play
  UI->>UC: execute(recordingId, config)
  UC->>RR: getById(recordingId)
  RR-->>UC: Recording file path
  UC->>AE: startPlayback(filePath, config)
  AE-->>EV: progress and buffering and errors
  UI->>EV: subscribe
  EV-->>UI: state updates
  UI-->>U: Update controls and progress
```

3) Sync Flow (Mermaid)
```mermaid
sequenceDiagram
  participant BG as Background Worker
  participant RR as RecordingRepository
  participant API as FastAPI
  participant S3 as Object Storage

  BG->>RR: listUnsynced()
  RR-->>BG: [recordings...]
  BG->>API: requestSignedUrl(recordingId, metadata)
  API-->>BG: PUT URL (time-limited)
  BG->>S3: upload(file)
  S3-->>BG: 200 OK
  BG->>API: confirmUpload(recordingId)
  API-->>BG: synced
  BG->>RR: markSynced(recordingId)
```

---

Core Domain Data Model

```mermaid
classDiagram
  class Ayah {
    int surahNumber
    int ayahNumber
    int globalIndex
    String arabicText
    String transliteration
    int revelationOrder
  }

  class Chunk {
    String id
    int startVerse
    int endVerse
    ChunkStrategy strategy
    ChunkStatus status
    DateTime createdAt
    DateTime passedAt
  }

  class Recording {
    String id
    String chunkId
    String localFilePath
    String cloudUrl
    Duration duration
    DateTime recordedAt
    bool isSynced
    AudioMetadata metadata
  }

  class ReviewEvent {
    String id
    String chunkId
    DateTime reviewedAt
    ReviewOutcome outcome
    Duration timeSpent
    int repetitionCount
  }

  class UserSettings {
    RepetitionConfig repetition
    AudioEffectPreset effects
    double playbackSpeed
    ChunkStrategy preferredStrategy
    DailyGoal goals
  }

  Chunk "1" o-- "*" Recording : has
  Chunk "1" o-- "*" ReviewEvent : tracked by
```

Notes
- Minimum chunk = 1 ayah (endVerse >= startVerse)
- All domain logic is Pure Dart (no Flutter, no IO)
- Repository interfaces return Either<Failure, T> (fpdart)

---

Cross-Cutting Concerns

Testing
- Domain: 100% coverage (pure logic)
- Application: 80%+ (use cases, providers)
- Widget tests for critical UI; E2E for critical flows
- Prefer TDD for complex logic (e.g., SRS)

Security & Privacy
- Audio recordings are highly sensitive
- Local: store paths in secure storage; files in app-private directories
- Network: HTTPS only, OAuth and JWT; signed URLs with expiration
- No sensitive data in logs; GDPR data export/deletion supported

Performance
- Audio latency < 50ms; 60 FPS UI
- Background playback via Foreground Service (Android) and AVAudioSession (iOS)
- Efficient wake locks; batch sync; dispose autoDispose providers

---

Best-Practice Design Patterns

- Use Case (Command) pattern per action
  - One file per action, no shared state, SRP
  - Input via params object/value objects; return Either<Failure, T>
  - Example
    ```dart
    class StartPlayback {
      final RecordingRepository _repo;
      final AudioEngine _engine;
      StartPlayback(this._repo, this._engine);

      Future<Either<Failure, Unit>> execute(StartPlaybackParams p) async {
        final rec = await _repo.getById(p.recordingId);
        return rec.fold(left, (r) async {
          await _engine.startPlayback(r.localFilePath, p.config);
          return right(unit);
        });
      }
    }
    ```
- Repository pattern (Dependency Inversion)
  - Domain owns repository interfaces
  - Core implements and maps DB/Network DTOs ↔ Domain entities
  - Inject implementations via Riverpod providers
- Value Objects for validation and invariants
  - Encapsulate creation rules (e.g., AyahRange, RepetitionConfig)
  - Ensure entities are always in valid states
- Failure-centric flow with Either
  - No thrown exceptions leaving application/domain
  - Map infra errors to domain Failures early
- Strategy pattern for pluggable behaviors
  - ChunkingStrategy (surah/custom/traditional/revelation-order)
  - SRS scheduler variants if needed
- Provider-based composition (DI with Riverpod)
  - Providers expose repo impls, use cases, and state notifiers
  - Keep ConsumerWidget free of business logic
- Mapper layer (DTO ↔ Entity)
  - Isolate serialization/deserialization
  - Zero IO in mappers; pure transformations
- Event streaming over Platform Channels
  - MethodChannel for commands, EventChannel for progress/states
  - Backpressure-friendly updates (batch/throttle)
- Background-safe orchestration
  - Android Foreground Service + MediaSession
  - iOS AVAudioSession(.playback) + RemoteCommandCenter
- Testing patterns
  - Pure unit tests for domain/services (100% coverage target)
  - Use case tests mocking repositories and platform interfaces
  - Widget tests using AsyncValue patterns; no real IO

Additional Design Patterns
- Facade pattern for AudioPlatform to expose a minimal API to Application/UI
- Adapter pattern to map platform DTOs/events to Domain models
- Builder (or fluent) for PlaybackConfig and RepetitionConfig to keep construction safe/expressive
- Observer (pub/sub) via Riverpod: platform event streams feed providers/state notifiers
- Command pattern for background workers (sync, prefetch) with retry and idempotency

Checklist alignment
- Presentation → Application → Domain; Core implements Domain ports
- No Flutter imports in domain; no DB/HTTP in presentation
- Const widgets; providers defined at top-level; AsyncValue.when for UI states
- Sensitive data: secure storage; signed URLs; HTTPS-only

---

References
- .clinerules/flutter-architecture.md (layering, rules, naming)
- .clinerules/native-code.md (Kotlin/Swift audio engine)
- .clinerules/security-privacy.md (safeguards, OAuth, storage)
- .clinerules/testing-standards.md (coverage, pyramids, examples)
- memory-bank/systemPatterns.md (patterns, flows)
- memory-bank/techContext.md (stack, tooling, setup)
- memory-bank/projectbrief.md, productContext.md (vision & scope)

Appendix: How to Read This Document
- Use the ASCII schema for a quick mental model of Clean Architecture
- Use context and container diagrams to understand deployment boundaries
- Use sequence diagrams to trace critical flows end-to-end
- Consult module mapping when adding or locating code
