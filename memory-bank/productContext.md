# Product Context

## Why This Project Exists

### Problem Statement
Traditional Quran memorization (Hifz) requires:
- **Significant time commitment**: Hours of active study daily
- **Dedicated study sessions**: Difficult for working professionals
- **Constant repetition**: Manual tracking of review schedules
- **Access to teachers**: Not always available or affordable
- **Motivation maintenance**: Easy to lose momentum

### The Opportunity
**Passive learning through audio repetition** is proven but underutilized:
- People spend hours daily with headphones (commuting, exercising, chores)
- Hearing your own voice enhances memory retention
- Spaced repetition is scientifically proven for long-term memory
- Mobile devices enable "learning everywhere"

### Our Solution
Enable Quran memorization through **passive listening** to self-recorded recitations during daily activities, making Hifz accessible to anyone with a smartphone and earbuds.

## Problems This Solves

### For Busy Professionals
- ✅ Memorize while commuting, exercising, doing chores
- ✅ No need for dedicated study time
- ✅ Progress despite busy schedule
- ❌ Traditional method requires 2-3 hours of focused study

### For Self-Learners
- ✅ Learn at your own pace
- ✅ Track progress objectively
- ✅ Get instant feedback through playback
- ❌ Traditional method requires teacher access

### For Forgetful Reviewers
- ✅ Automated spaced repetition scheduling
- ✅ Systematic review prevents forgetting
- ✅ Analytics show retention patterns
- ❌ Manual tracking is error-prone and demotivating

### For Audio Learners
- ✅ Leverage audio learning preference
- ✅ Hear proper recitation (your own voice)
- ✅ Multisensory engagement
- ❌ Text-only approaches don't suit everyone

## How It Should Work

### User Journey - First Time User

1. **Onboarding** (2 minutes)
   - Sign in with Google
   - Choose chunking strategy (traditional/revelation order/custom)
   - Set initial goal (e.g., "1 verse per day")

2. **First Recording** (5-10 minutes)
   - Browse Quran structure
   - Select first chunk (e.g., Al-Fatiha)
   - Record recitation
   - Review playback
   - Adjust speed/effects if desired

3. **Start Passive Learning** (ongoing)
   - Enable background playback
   - Put on headphones
   - Go about daily activities
   - Chunk plays on repeat with configured repetitions

4. **Mark as Passed** (when ready)
   - After sufficient exposure (days/weeks)
   - Mark chunk as memorized
   - System schedules next chunk
   - Old chunks added to review queue (SRS)

### Daily Experience - Active User

**Morning** (1 minute):
- Open app
- See today's progress
- Start playback of current chunk
- Close app, music plays in background

**Throughout Day** (passive):
- Headphones on during commute/exercise/chores
- Chunk plays repeatedly (e.g., each verse 3x, chunk 5x = 15 plays/verse)
- No active engagement needed

**Evening** (2 minutes):
- Check daily stats
- Adjust repetition count if needed
- Mark chunk as passed if ready
- System suggests next chunk

**Weekly Review** (10 minutes):
- Review analytics
- See completion prediction
- Adjust goals based on velocity
- Review old chunks (SRS scheduling)

### User Experience Goals

#### Frictionless
- **One-tap resume**: Quick launch to continue playback
- **Smart defaults**: Sensible initial settings
- **Auto-save**: Never lose recordings
- **Offline-first**: Works without internet

#### Motivating
- **Visible progress**: Clear metrics and milestones
- **Achievable goals**: Realistic daily targets
- **Celebration moments**: Achievements and streaks
- **Predictive timeline**: "You'll finish in 18 months"

#### Flexible
- **Custom chunks**: Define your own ranges
- **Multiple strategies**: Traditional, revelation order, or custom
- **Adjustable speed**: Match your learning pace
- **Personal settings**: Effects, repetitions, ambient sounds

#### Respectful
- **Privacy-first**: Your recordings stay private
- **No ads**: Clean, focused experience
- **Optional sharing**: Share only if you want
- **Accessible**: Arabic text, RTL support, large fonts

## User Personas

### Ahmed - Busy Professional
- **Age**: 32, Software Engineer
- **Goal**: Memorize Quran despite 60hr/week job
- **Behavior**: Listens during 1hr commute + gym sessions
- **Key Feature**: Background playback with auto-repeat
- **Success**: Completes 1 juz in 6 months

### Fatima - University Student
- **Age**: 21, Pre-med Student
- **Goal**: Complete Hifz before graduation
- **Behavior**: Studies Quran during study breaks, walks
- **Key Feature**: Analytics showing progress vs. goals
- **Success**: On track to finish in 2 years

### Yusuf - Retiree
- **Age**: 68, Retired Teacher
- **Goal**: Perfect existing Hifz + fill gaps
- **Behavior**: Morning routine + afternoon review
- **Key Feature**: Spaced repetition for review
- **Success**: Maintains mastery of full Quran

## Design Principles

### 1. Passive-First
- Default to continuous playback
- Minimize user interaction
- Smart automation

### 2. Progress-Visible
- Always show where you are
- Celebrate milestones
- Predict completion

### 3. Audio-Centric
- Recording quality matters
- Effects enhance experience
- Platform audio integration

### 4. Flexible-Structure
- Multiple chunking strategies
- User-defined ranges
- Adaptable to learning styles

### 5. Privacy-Respectful
- Encrypted by default
- Opt-in sharing only
- Clear data controls

## Competitive Advantages

vs. Traditional Hifz:
- ✅ No teacher required
- ✅ Learn during "dead time"
- ✅ Objective progress tracking
- ✅ Automated review scheduling

vs. Quran Apps:
- ✅ User's own voice (better retention)
- ✅ Passive learning (no active reading)
- ✅ Nested repetition system
- ✅ Long-term completion prediction

vs. Generic Audio Apps:
- ✅ Quran-specific chunking
- ✅ Spaced repetition built-in
- ✅ Progress tracking & analytics
- ✅ Specialized audio effects

## Feature Priorities

### MVP (Must Have)
- ✅ Record & playback audio
- ✅ Basic chunk selection
- ✅ Speed control
- ✅ Nested repetition
- ✅ Background playback
- ✅ Local storage

### V1 (Should Have)
- ✅ Cloud sync
- ✅ Audio effects
- ✅ Progress tracking
- ✅ Spaced repetition
- ✅ Analytics dashboard

### V2 (Nice to Have)
- ✅ Tafsir integration
- ✅ Sharing recordings
- ✅ Gamification
- ✅ Social features
- ✅ Advanced analytics

## Success Criteria

### User Metrics
- 60%+ of users record at least 5 chunks
- 40%+ of users active after 30 days
- Average 1+ hour daily listening time
- 80%+ user satisfaction (NPS > 40)

### Learning Outcomes
- Users complete chunks 2x faster than traditional methods
- Retention rate > 85% after 30 days
- 30%+ of users complete at least 1 juz

### Technical Performance
- <50ms audio latency
- <5% battery drain per hour of playback
- 99.9% uptime for sync service
- <2 second app launch time

## Open Questions
- Optimal default repetition counts?
- Best onboarding flow for non-technical users?
- How to balance analytics vs. privacy?
- Should we add social/competitive features?
