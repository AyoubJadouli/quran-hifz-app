# 🕌 Quran Memorization App (Hifz through Passive Listening)

Complete Flutter + FastAPI project configured for AI-assisted development with **Cline**.

## 🎯 Core Concept

Achieve **effortless Quran memorization** by listening to your own recitation during daily activities. No dedicated study time required - just wear headphones and let continuous playback embed verses in memory.

---

## 📁 Project Structure

```
quran-hifz-app/
├── .clinerules/                   # 🎯 Cline AI rules (auto-loaded)
│   ├── memory-bank.md             # Memory Bank protocol
│   ├── flutter-architecture.md    # Clean Architecture rules
│   ├── native-code.md             # Kotlin/Swift guidelines
│   ├── security-privacy.md        # Security requirements
│   ├── testing-standards.md       # Testing requirements
│   └── workflows/                 # Automation workflows
│       ├── create-feature.md      # New feature automation
│       ├── run-tests.md           # Test suite automation
│       └── update-docs.md         # Documentation sync
│
├── memory-bank/                   # 📚 Project context (persistent)
│   ├── projectbrief.md            # Foundation (what we're building)
│   ├── productContext.md          # Why it exists
│   ├── systemPatterns.md          # Architecture patterns
│   ├── techContext.md             # Tech stack
│   ├── activeContext.md           # Current work focus
│   ├── progress.md                # Status & milestones
│   ├── features/                  # Feature documentation
│   └── adr/                       # Architecture decisions
│
├── apps/mobile/                   # 📱 Flutter app (Clean Architecture)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/                  # Infrastructure (DB, network, audio)
│   │   ├── domain/                # Business logic (pure Dart)
│   │   ├── application/           # Use cases & state (Riverpod)
│   │   └── presentation/          # UI (widgets & screens)
│   ├── android/                   # Native Android (Kotlin)
│   ├── ios/                       # Native iOS (Swift)
│   └── test/                      # All tests
│
├── packages/                      # 📦 Shared packages
│   ├── quran_data/                # Quran text & metadata
│   └── audio_core/                # Audio interfaces
│
├── services/api/                  # ⚙️ FastAPI backend
│   ├── src/
│   │   ├── api/v1/                # REST endpoints
│   │   ├── core/                  # Config & database
│   │   ├── models/                # SQLAlchemy models
│   │   ├── schemas/               # Pydantic DTOs
│   │   └── services/              # Business logic
│   └── tests/                     # Backend tests
│
├── docs/                          # 📖 Documentation
└── scripts/                       # 🔧 Automation scripts
```

---

## 🚀 Quick Start with Cline

### Prerequisites
1. **Cline** installed in VS Code
2. **Flutter** 3.16+ installed
3. **Python** 3.11+ (for backend)
4. **Git** configured

### Setup Steps

```bash
# 1. Clone/extract project
cd quran-hifz-app

# 2. Install Flutter dependencies
cd apps/mobile
flutter pub get

# 3. Install backend dependencies
cd ../../services/api
pip install -r requirements.txt

# 4. Start using Cline!
# Open Cline in VS Code and say:
```

**In Cline chat:**
```
follow your custom instructions
```

Cline will:
✅ Load all `.clinerules` files
✅ Read entire Memory Bank
✅ Understand project context
✅ Continue where last session ended

---

## 🤖 Working with Cline

### Core Commands

| Command | Purpose |
|---------|---------|
| `follow your custom instructions` | Load all context (start of every task) |
| `update memory bank` | Update project documentation |
| `/create-feature.md` | Automated feature scaffolding |
| `/run-tests.md` | Run full test suite |
| `/update-docs.md` | Sync documentation |

### Workflows

**Create a New Feature:**
```
/create-feature.md
```
Cline will guide you through creating all necessary files following Clean Architecture.

**Run Tests:**
```
/run-tests.md
```
Cline runs tests, generates coverage, and provides a summary.

**Update Documentation:**
```
/update-docs.md
```
Cline syncs Memory Bank with code changes.

### Development Modes

**Plan Mode** (Strategy):
- Discuss architecture
- Review patterns
- Design features
- No code changes

**Act Mode** (Implementation):
- Write code
- Create files
- Run tests
- Update docs

Toggle between modes as needed!

## 🎙️ Recording Behavior (MVP)
- Recording is segmented per ayah within a selected chunk.
- Files are saved under Documents/recordings/session_{timestamp}/ as s{surah(3d)}_a{ayah(3d)}_{suffix}.m4a
  - Example: s002_a255_Hafs.m4a or s002_a255_4821.m4a
- On Finish, you can enter an optional recitation name to use as the suffix; if left empty, a random 4-digit number is used.
- Each saved session stores ayah-level file paths in RecordingSegment.filePath for future playback/processing.

---

## 📋 Project Conventions

### Architecture Rules (Enforced by Cline)

**Clean Architecture Layers:**
```
Presentation → Application → Domain ← Core
```

**Domain Layer (Pure Dart):**
- ✅ ONLY `dart:*` imports
- ✅ Business logic
- ❌ NO Flutter
- ❌ NO external packages

**Testing Requirements:**
- Domain: 100% coverage
- Application: 80%+
- Overall: 70%+

### File Naming

```dart
// Screens
playback_screen.dart

// Widgets
waveform_visualizer.dart

// Providers
playback_provider.dart

// Use Cases
start_playback.dart
create_chunk.dart

// Entities
chunk.dart
recording.dart
```

### Cline Rules Location

All rules in `.clinerules/` are automatically loaded.

**Key files:**
- `memory-bank.md` - How Cline maintains context
- `flutter-architecture.md` - Clean Architecture enforcement
- `native-code.md` - Kotlin/Swift patterns
- `security-privacy.md` - Security requirements
- `testing-standards.md` - Test expectations

---

## 🧪 Testing

### Run All Tests
```bash
cd apps/mobile
flutter test --coverage
```

### Run Specific Tests
```bash
# Domain tests only
flutter test test/unit/domain/

# With coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

### Via Cline
```
/run-tests.md
```

---

## 🔧 Development

### Flutter App
```bash
cd apps/mobile

# Run on iOS
flutter run -d ios

# Run on Android
flutter run -d android

# Build release
flutter build apk --release
flutter build ios --release
```

### Backend API
```bash
cd services/api

# Run dev server
uvicorn src.main:app --reload

# Run tests
pytest tests/

# Generate OpenAPI docs
python -m src.main --openapi > docs/api/openapi.yaml
```

---

## 📚 Memory Bank System

### What is Memory Bank?

Cline's memory resets between sessions. **Memory Bank** is how Cline maintains context.

### Core Files

| File | Purpose | Update Frequency |
|------|---------|------------------|
| `projectbrief.md` | Foundation (what we're building) | Rarely |
| `productContext.md` | Why it exists | Rarely |
| `systemPatterns.md` | Architecture patterns | When patterns emerge |
| `techContext.md` | Tech stack & setup | When tools change |
| `activeContext.md` | Current work focus | **Frequently** |
| `progress.md` | Status & milestones | **Frequently** |

### Updating Memory Bank

**Automatic:** Cline updates as work progresses

**Manual:**
```
update memory bank
```

Cline will review ALL files and update based on current work.

---

## 🔐 Security Notes

**Audio recordings are highly sensitive** (contain user's voice).

**Requirements:**
- ✅ Encrypted at rest (flutter_secure_storage)
- ✅ HTTPS only (no HTTP)
- ✅ OAuth tokens in secure storage
- ✅ Signed URLs for cloud storage
- ❌ NO sensitive data in logs
- ❌ NO plain text storage

See `.clinerules/security-privacy.md` for complete rules.

---

## 🎯 Next Steps

### For First-Time Setup

1. **Review Project Brief:**
   ```
   open memory-bank/projectbrief.md
   ```

2. **Understand Architecture:**
   ```
   open .clinerules/flutter-architecture.md
   ```

3. **Start Cline:**
   ```
   follow your custom instructions
   ```

4. **Create First Feature:**
   ```
   /create-feature.md
   ```

### Current Status

See `memory-bank/progress.md` for:
- ✅ What's done
- 🟡 In progress
- 🔴 Not started

---

## 📖 Additional Resources

- **Cline Docs**: https://docs.cline.bot
- **Memory Bank Guide**: https://docs.cline.bot/features/cline-memory-bank
- **Flutter Docs**: https://docs.flutter.dev
- **FastAPI Docs**: https://fastapi.tiangolo.com
- **Clean Architecture**: https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html

---

## 🤝 Contributing

1. Read `.clinerules/` files to understand standards
2. Review `memory-bank/` for context
3. Use Cline workflows for consistency
4. Write tests (100% domain coverage)
5. Update Memory Bank after changes

---

## 📄 License

[Your License Here]

---

## 💡 Tips for Success

1. **Always start with:** `follow your custom instructions`
2. **Use workflows** for repetitive tasks
3. **Let Cline update** Memory Bank automatically
4. **Read `.clinerules/`** to understand patterns
5. **Test everything** (Cline enforces 70%+ coverage)

---

**Built for AI-assisted development with Cline** 🤖

For questions about Cline integration, see `.clinerules/memory-bank.md`.
