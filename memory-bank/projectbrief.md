# Project Brief: Quran Memorization App

## Core Objective

Build a **cross-platform mobile application** (iOS, Android, Web) that enables **effortless Quran memorization (Hifz)** through **passive listening** to self-recorded recitations.

## The Core Philosophy: Passive Learning

**Problem**: Traditional Hifz requires hours of active, focused study - a barrier for busy people.

**Solution**: Users achieve memorization by **simply listening** to their own voice reciting Quranic verses during daily activities (commuting, exercising, household tasks).

**Key Insight**: Continuous exposure to one's own recitation, through repeated playback, embeds verses in memory with minimal active effort.

## How It Works

### User Workflow
1. **Record**: User selects a chunk (e.g., 5 verses) and records their recitation
2. **Configure**: Sets up nested repetition (e.g., repeat each verse 3x, then repeat whole chunk 5x)
3. **Listen**: Wears headphones and lets the app play continuously in background
4. **Internalize**: Through repeated passive exposure, verses become memorized
5. **Progress**: Marks chunk as "passed" when memorized, moves to next chunk

### Core Features Required

#### 1. Audio Recording System
- Record self-recitation of selected Quranic chunks
- Store multiple takes per chunk
- Import external audio files
- Crop recordings to match text segments

#### 2. Intelligent Playback Engine
- **Nested Repetition**: 
  - Repeat each verse N times
  - Then repeat entire chunk M times
  - Formula: Total plays = N (verse) × M (chunk)
- **Speed Control**: 0.5x - 2.0x with pitch preservation
- **Background Playback**: CRITICAL - must work with screen locked
- **Multi-chunk Queue**: Sequential playback in Quranic order

#### 3. Chunking Strategies
- **Traditional**: Juz, Hizb, Rub', Thumn divisions
- **Revelation Order**: Chronological sequence
- **Custom**: User-defined ranges
- **Surah-based**: Complete chapters
- **Constraint**: Minimum unit = 1 complete ayah (verses indivisible)

#### 4. Audio Enhancement
- **Room Effects**: Studio, Small Room, Hall, Open Space
- **Voice Processing**: Noise reduction, EQ, compression
- **Ambient Mixing**: Rain, nature sounds, white noise (volume controlled)

#### 5. Progress Tracking & Analytics
- Ayat memorized count
- Daily/weekly velocity
- **Predictive Calculator**: Estimates completion time based on:
  - Average ayat/day rate
  - Session frequency
  - Historical trends
  - Daily listening hours

#### 6. Cloud Sync & Sharing
- Google OAuth authentication
- Server-side recording storage
- Download recordings locally
- Share recitations via links

#### 7. Additional Features
- Tafsir (commentary) integration
- Gamification (streaks, achievements)
- Directional modes (Forward/Reverse, Mushaf/Revelation order)
- Spaced Repetition System (SRS) for review scheduling

## Technical Constraints

### Platform Requirements
- **Primary**: iOS + Android (native performance critical)
- **Secondary**: Web (PWA for accessibility)
- **Offline-First**: Core functionality works without internet

### Audio Requirements
- **Background Playback**: MANDATORY for passive listening
  - Android: Foreground Service + MediaSession
  - iOS: AVAudioSession.playback + RemoteCommandCenter
- **Low Latency**: <50ms for responsive controls
- **Battery Efficient**: Optimized for hours-long playback
- **High Quality**: Clear voice recording (AAC 128kbps minimum)

### Data Constraints
- **Ayah Atomicity**: Verses are indivisible (can't split mid-ayah)
- **Quran Text**: 6,236 total verses across 114 surahs
- **Privacy Critical**: Audio recordings contain user's voice

### Storage Considerations
- Local: Drift (SQLite) for offline-first
- Cloud: S3/GCS with signed URLs
- Recordings: Encrypted on device, private in cloud

## Success Metrics

### User Engagement
- 60%+ of users record 5+ chunks in first week
- 40%+ active users after 30 days
- Average 1+ hour daily listening time

### Hifz Progress
- Users average 10+ ayat memorized per week
- 80%+ chunk pass rate (after setting repetitions)
- 70%+ user satisfaction with prediction accuracy

### Technical Performance
- Background playback works 99%+ of time
- <2 second app launch time
- <100MB storage for 50 recordings
- 95%+ test coverage (domain layer 100%)

## Non-Goals (Out of Scope for MVP)

- ❌ Live lessons with teachers
- ❌ Community features (forums, social)
- ❌ Advanced tajweed analysis (automated voice correction)
- ❌ Multiple languages (Arabic text only in MVP)
- ❌ Tablet-optimized UI (phone-first)

## Target Audience

### Primary Users
- **Busy Professionals**: Want to memorize but lack study time
- **Students**: Juggling school and Quran memorization
- **Parents**: Limited focused time due to childcare

### User Characteristics
- Age: 15-50
- Tech Savvy: Comfortable with mobile apps
- Motivated: Have memorization goals
- Time-Constrained: Need flexible learning methods

## Business Model (Future)

- Free tier: Limited chunks, basic features
- Premium: Unlimited chunks, all features, cloud sync
- Enterprise: Mosque/Madrasah multi-user licenses

## Timeline Estimate

### MVP (Core Features) - 4-6 weeks
- Audio recording & playback
- Nested repetition
- Basic chunking (custom ranges)
- Local storage only
- Basic UI

### V1 (Full Features) - 6-8 weeks (after MVP)
- All chunking strategies
- Audio effects & ambient mixing
- Cloud sync & auth
- Progress analytics
- SRS scheduling
- Background playback optimization

### V2 (Enhanced) - 4-6 weeks (after V1)
- Tafsir integration
- Advanced gamification
- Sharing features
- Multi-platform (iOS + Android + Web)

**Total to V2**: 16-22 weeks

## Why This Will Work

1. **Leverages Existing Behavior**: People already listen to audio during commute/exercise
2. **Reduces Friction**: No need to carve out study time - integrate into daily routine
3. **Personal Voice**: Hearing own recitation is more engaging than external recordings
4. **Proven Pattern**: Spaced repetition + passive exposure = effective memorization
5. **Mobile-First**: Always accessible in pocket

---

**This document is the foundation**. All other Memory Bank files build upon these goals and constraints.
