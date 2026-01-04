# Active Context

## Current Focus
**Phase**: MVP foundation (recording & playback)
**Goal**: Implement per-ayah recording with optional recitation suffix; refine UI and prepare iOS parity

## Recent Changes

- Implemented per-ayah recording flow: each ayah is recorded to a separate file, while the session displays the full chunk range being recorded.
- Added optional recitation name prompt on Finish; if omitted, a random 4-digit suffix is applied. All ayah files get renamed to include the chosen suffix.
- Persisted per-ayah file paths in RecordingSegment.filePath to enable ayah-level playback/processing.
- Updated top bar Next Chunk button styling: left-facing double-arrow icon with green border and label format "<< end-start".
- Created comprehensive project structure
- Established repository rules and development workflow
- Defined Memory Bank system
- Documented architecture patterns
- Set up troubleshooting protocol
- Scaffolded Flutter app layers (domain, application, presentation)
- Implemented platform channel contract (AudioPlatform) and Riverpod playback provider
- Added native stubs: iOS (Swift: AudioEnginePlugin, PlaybackController, AudioRecorder, Info.plist) and Android (Kotlin: AudioEnginePlugin, PlaybackController, Foreground Service, AndroidManifest)
- Added platform entrypoints and plugin registration (AppDelegate.swift, MainActivity.kt)
- Added tests scaffolding (domain/application/widget) and analysis_options.yaml
- Added automation scripts: bootstrap_flutter_skeleton.sh, bootstrap_native_stubs.sh, add_entrypoints.sh, add_tests.sh, init_flutter_project.sh

## Next Steps (Ordered Priority)

### Immediate (Next Session)
1. **Initialize real Flutter project**
   - Install Flutter SDK and add 'flutter' to PATH
   - Run: bash tmp/scripts/init_flutter_project.sh (generates ios/android via 'flutter create' and merges our stubs)
   - The script runs flutter pub get; verify dependencies resolve

2. **Build and verify native stubs compile**
   - iOS: open ios/Runner.xcworkspace in Xcode or run: flutter build ios
   - Android: run: flutter build apk

3. **Define Core Domain Models**
   - Implement Ayah entity
   - Implement Chunk entity
   - Implement Recording entity
   - Add validation logic

### Short Term (This Week)
4. **Basic Audio Recording** (MVP Critical)
   - Platform channel interface
   - Android audio recorder implementation
   - iOS audio recorder implementation
   - Simple save to local storage

5. **Basic Playback** (MVP Critical)
   - Audio playback interface
   - Platform channel setup
   - Native playback controllers
   - Speed control (0.5x - 2.0x)

6. **Chunk Selection UI**
   - Surah list screen
   - Ayah range selector
   - Create chunk functionality
   - Display selected chunks

### Medium Term (Next 2 Weeks)
7. **Local Storage Layer**
   - Drift database setup
   - Repository implementations
   - Migration strategy
   - Basic CRUD operations

8. **Nested Repetition Playback**
   - Verse repetition counter
   - Chunk repetition counter
   - Progress indicator UI
   - Sequential chunk playback

9. **Basic UI/UX**
   - Home screen with chunk list
   - Recording screen
   - Playback screen
   - Settings screen (basic)

## Active Decisions and Considerations

### Decision 1: State Management Approach
**Status**: ✅ Decided - Riverpod
**Rationale**:
- Type-safe
- Compile-time safety
- Better testability than Provider
- Auto-dispose functionality
- Good community support

### Decision 2: Local Database
**Status**: ✅ Decided - Drift (SQLite)
**Rationale**:
- Type-safe SQL in Dart
- Excellent migration support
- Good performance
- Cross-platform
- Reactive streams

**Alternative Considered**: Hive
**Why Not**: Less structured, harder migrations

### Decision 3: Audio Recording Format
**Status**: 🤔 Under Consideration
**Options**:
1. AAC (128kbps) - Good quality, small size, wide support
2. MP3 (192kbps) - Universal compatibility
3. OPUS (96kbps) - Best quality-to-size ratio

**Leaning Toward**: AAC
**Next**: Test file sizes and quality on both platforms

### Decision 4: Chunking Strategy Implementation
**Status**: 🤔 Planning
**Question**: Should all chunking strategies be implemented in MVP?
**Options**:
1. Just free-form (simplest)
2. Free-form + traditional divisions
3. All strategies from day 1

**Leaning Toward**: Free-form + traditional
**Rationale**: Most users will want traditional, free-form adds flexibility

### Decision 5: Cloud Storage Provider
**Status**: 📋 Deferred to Phase 2
**Options**:
- AWS S3
- Google Cloud Storage
- MinIO (self-hosted)
- rclone (most flexible)

**Decision**: Start with local-only, add cloud in V1

## Important Patterns and Preferences

### Architectural Patterns
- **Clean Architecture**: Strictly enforce layer separation
- **Repository Pattern**: All data access through repositories
- **Use Case Pattern**: One use case per user action
- **Provider Pattern**: Riverpod for dependency injection

### Code Style Preferences
- **Immutability**: Prefer final over var
- **Null Safety**: Leverage Dart's null safety fully
- **Documentation**: Document public APIs and complex logic
- **Testing**: TDD where possible, especially for domain logic

### File Organization
- Feature-based structure in application layer
- Pure domain logic isolated
- Platform code strictly separated

### Error Handling Strategy
- Custom domain exceptions
- AsyncValue for UI state
- Graceful degradation
- Log to troubleshooting.md for recurring issues

## Learnings and Project Insights

### Key Insight 1: Ayah Atomicity Is Critical
**Learning**: Verses (ayat) cannot be split - this affects all chunking logic
**Impact**: Simplifies validation, constrains UI, affects database schema
**Action**: Build this constraint into all data models from start

### Key Insight 2: Background Playback Is Non-Trivial
**Learning**: Each platform has different requirements for background audio
**Impact**: Need platform-specific implementations, can't rely on plugins alone
**Action**: Invest time in native code early, test thoroughly

### Key Insight 3: User's Own Voice Matters
**Learning**: Recording quality affects retention (from product research)
**Impact**: Need good noise reduction, clear recording UI
**Action**: Prioritize recording quality over advanced effects initially

### Key Insight 4: Passive Listening = Battery Efficiency Critical
**Learning**: Users will play for hours daily
**Impact**: Battery drain is a key UX metric
**Action**: Profile early and often, optimize playback loop

### Pattern Discovered: Nested Repetition Complexity
**Observation**: Nested repetition (verse × chunk) is more complex than initially thought
**Example**: 3 verses, repeat each 3x, repeat chunk 5x = complex state management
**Solution Strategy**: State machine for playback, clear progress indicators
**Reference**: See systemPatterns.md for detailed flow

### Pattern Discovered: Sync Conflicts Rare
**Observation**: Single user per account, recordings rarely conflict
**Simplification**: Last-write-wins for settings, keep both for recordings
**Benefit**: Simpler sync logic, fewer edge cases

## Current Blockers
None currently - in planning phase.

## Questions for User/Team

1. **Recording Quality vs. File Size**:
   - Should we prioritize quality or storage efficiency?
   - Default bitrate? (suggestion: 128kbps AAC)

2. **Gamification Depth**:
   - How elaborate should achievements be in MVP?
   - Simple streaks or full achievement system?

3. **Tafsir Integration**:
   - Which Tafsir source? (Jalalayn, Ibn Kathir, etc.)
   - Show inline or separate screen?
   - Include in MVP or defer?

4. **Analytics Privacy**:
   - What level of analytics is acceptable?
   - Anonymous aggregate only?
   - Opt-in for detailed tracking?

## Risks and Mitigation

### Risk 1: Platform Audio Complexity
**Risk**: Native audio implementation may be harder than expected
**Impact**: Could delay MVP
**Mitigation**: Start with simple recording/playback, add effects later
**Contingency**: Use existing audio plugins (just_audio) for MVP if needed

### Risk 2: Background Playback Restrictions
**Risk**: iOS/Android may restrict background audio more than expected
**Impact**: Core feature may not work as intended
**Mitigation**: Test early on real devices, follow platform guidelines strictly
**Contingency**: Offer "active playback" mode if background fails

### Risk 3: Scope Creep
**Risk**: Feature set is large, easy to over-engineer
**Impact**: Never ship MVP
**Mitigation**: Strict MVP definition, defer nice-to-haves
**Contingency**: Time-box features, cut if not ready

## Tools and Workflow Notes

### Git Workflow
- Feature branches for each major feature
- PR reviews (self or team)
- Squash commits for clean history

### Testing Approach
- TDD for domain logic
- Widget tests for critical UI
- Integration tests for user flows
- Manual testing on real devices

## References to Other Docs
- Architecture decisions: memory-bank/adr/
- Feature details: memory-bank/features/
- Issue tracking: memory-bank/troubleshooting.md
- Project overview: memory-bank/projectbrief.md
