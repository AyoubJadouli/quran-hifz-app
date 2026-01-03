# Tech Context

## Technology Stack

### Frontend (Mobile + Web)
- **Framework**: Flutter 3.16+
- **Language**: Dart 3.2+
- **State Management**: Riverpod 2.4+
- **Navigation**: GoRouter 13.0+
- **Local Database**: Drift (sqlite3)
- **Secure Storage**: flutter_secure_storage
- **HTTP Client**: dio 5.4+

### Native Audio Modules
**Android**:
- **Language**: Kotlin 1.9+
- **Audio Engine**: ExoPlayer 2.19+
- **Effects**: AudioEffect API (Android SDK)
- **Background**: Foreground Service + MediaSession

**iOS**:
- **Language**: Swift 5.9+
- **Audio Engine**: AVAudioEngine (AVFoundation)
- **Effects**: Audio Units (AudioToolbox)
- **Background**: AVAudioSession + RemoteCommandCenter

### Backend
- **Framework**: FastAPI 0.104+
- **Language**: Python 3.11+
- **Database**: PostgreSQL 15+ (production) / SQLite (dev)
- **ORM**: SQLAlchemy 2.0+
- **Migration**: Alembic
- **Auth**: Google OAuth 2.0 (via authlib)
- **Storage**: S3-compatible (AWS S3, MinIO, or rclone)

### Infrastructure
- **Containerization**: Docker + Docker Compose
- **Web Server**: Uvicorn (ASGI)
- **Reverse Proxy**: Nginx (production)
- **CI/CD**: GitHub Actions

### Development Tools
- **Version Control**: Git
- **IDE**: VS Code / Android Studio / Xcode

## Development Setup

### Prerequisites
```bash
# Flutter SDK
flutter --version  # 3.16.0 or higher

# Dart SDK (comes with Flutter)
dart --version     # 3.2.0 or higher

# For Android
java --version     # JDK 17+
android --version  # Android SDK 33+

# For iOS (macOS only)
xcodebuild -version # Xcode 15+

# Python (backend)
python3 --version  # 3.11+
```

### Local Development Environment

#### 1. Clone Repository
```bash
git clone https://github.com/yourusername/quran-memo.git
cd quran-memo
```

#### 2. Flutter Setup
```bash
cd apps/mobile
flutter pub get
flutter pub run build_runner build  # Generate code
```

#### 3. Backend Setup
```bash
cd services/api
python3 -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
alembic upgrade head  # Run migrations
```

#### 4. Environment Variables
```bash
# apps/mobile/.env
GOOGLE_CLIENT_ID=your_client_id.apps.googleusercontent.com
API_BASE_URL=http://localhost:8000

# services/api/.env
DATABASE_URL=postgresql://user:pass@localhost:5432/quranahifz
JWT_SECRET=your_secret_key_here
GOOGLE_CLIENT_SECRET=your_google_secret
STORAGE_BUCKET=quranahifz-recordings
```

#### 5. Run Development Servers
```bash
# Backend
cd services/api
uvicorn src.main:app --reload --port 8000

# Mobile (iOS simulator)
cd apps/mobile
flutter run

# Mobile (Android emulator)
flutter run
```

## Project Structure

### Mobile App Structure
```
apps/mobile/
├── lib/
│   ├── main.dart
│   ├── core/              # Infrastructure
│   │   ├── audio/
│   │   ├── storage/
│   │   └── network/
│   ├── domain/            # Business logic (pure Dart)
│   │   ├── entities/
│   │   ├── value_objects/
│   │   └── services/
│   ├── application/       # Use cases + state
│   │   ├── audio/
│   │   ├── chunking/
│   │   └── progress/
│   └── presentation/      # UI
│       ├── screens/
│       ├── widgets/
│       └── theme/
├── android/               # Native Android code
├── ios/                   # Native iOS code
└── test/                  # Tests
```

### Backend Structure
```
services/api/
├── src/
│   ├── main.py
│   ├── api/v1/           # Route handlers
│   ├── core/             # Config, security
│   ├── models/           # SQLAlchemy models
│   ├── schemas/          # Pydantic schemas
│   ├── services/         # Business logic
│   └── utils/
├── alembic/              # DB migrations
├── tests/
└── requirements.txt
```

## Technical Constraints

### Platform Constraints

**Flutter**:
- Cannot access raw audio bytes directly (must use platform channels)
- File I/O requires platform-specific paths
- Background tasks limited (use Workmanager/flutter_background_service)

**Android**:
- Foreground service required for background audio
- Wake locks need permission
- Notification required for foreground service

**iOS**:
- Background audio requires specific capabilities
- AVAudioSession must be configured correctly
- App must handle interruptions (calls, Siri)

**Web**:
- No native audio effects (Web Audio API limited)
- File system access restricted
- Background playback not supported

### Performance Constraints
- Audio latency target: <50ms
- UI frame rate: 60 FPS
- App startup time: <2 seconds
- Sync operation: <5 seconds for 1MB file

### Storage Constraints
- Recording quality: 128kbps AAC (good quality, small size)
- Local storage: User's device capacity
- Cloud storage: 10GB per user (free tier)

## Dependencies

### Flutter Key Packages
```yaml
dependencies:
  flutter_riverpod: ^2.4.0
  go_router: ^13.0.0
  drift: ^2.13.0
  dio: ^5.4.0
  flutter_secure_storage: ^9.0.0
  google_sign_in: ^6.1.0
  audioplayers: ^5.2.0  # Fallback for simple playback
  just_audio: ^0.9.36   # Advanced audio player
  audio_service: ^0.18.12  # Background audio
  record: ^5.0.0        # Audio recording
  
dev_dependencies:
  flutter_test:
  mockito: ^5.4.0
  build_runner: ^2.4.0
  drift_dev: ^2.13.0
```

### Backend Key Packages
```txt
fastapi==0.104.1
uvicorn[standard]==0.24.0
sqlalchemy==2.0.23
alembic==1.12.1
psycopg2-binary==2.9.9
pydantic-settings==2.1.0
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
authlib==1.2.1
boto3==1.29.7  # For S3
python-multipart==0.0.6
```

## Build & Deployment

### Flutter Build Commands
```bash
# Android APK (debug)
flutter build apk --debug

# Android App Bundle (release)
flutter build appbundle --release

# iOS (release)
flutter build ios --release

# Web (PWA)
flutter build web --release
```

### Backend Deployment
```bash
# Build Docker image
docker build -t quranahifz-api:latest -f services/api/Dockerfile .

# Run with Docker Compose
docker-compose up -d

# Run migrations
docker-compose exec api alembic upgrade head
```

## Testing Setup

### Flutter Tests
```bash
# Unit tests
flutter test test/unit

# Widget tests
flutter test test/widget

# Integration tests
flutter test integration_test

# Coverage
flutter test --coverage
```

### Backend Tests
```bash
# Unit tests
pytest tests/unit

# Integration tests
pytest tests/integration

# Coverage
pytest --cov=src tests/
```

## Code Generation

### Flutter
```bash
# Generate Drift database code
flutter pub run build_runner build

# Watch mode (auto-regenerate)
flutter pub run build_runner watch

# Clean and rebuild
flutter pub run build_runner build --delete-conflicting-outputs
```

## Development Workflows

### Adding a New Feature
1. Create feature branch: `git checkout -b feature/new-feature`
2. Update Memory Bank if needed
3. Write tests (TDD)
4. Implement feature
5. Update documentation
6. Create PR

### Fixing a Bug
1. Document issue in troubleshooting.md
2. Create bug branch: `git checkout -b fix/bug-name`
3. Write failing test
4. Fix bug
5. Verify test passes
6. Update troubleshooting.md with solution

### Database Migrations (Backend)
```bash
# Auto-generate migration
alembic revision --autogenerate -m "Add recordings table"

# Review generated migration file
# Edit if needed

# Apply migration
alembic upgrade head

# Rollback
alembic downgrade -1
```

## Platform-Specific Notes

### Android Studio Setup
- Min SDK: 24 (Android 7.0)
- Target SDK: 34 (Android 14)
- Gradle: 8.0+
- Kotlin: 1.9+

### Xcode Setup
- Minimum iOS: 14.0
- Swift Version: 5.9
- Deployment Target: iOS 14.0+

### VS Code Extensions
- Flutter
- Dart
- GitLens
- Error Lens

## Performance Monitoring

### Tools
- Flutter DevTools (profiling)
- Android Profiler (native Android)
- Instruments (native iOS)
- Chrome DevTools (web)

### Metrics to Monitor
- Frame rendering time
- Memory usage
- Network requests
- Database query time
- Audio latency

## Security Tools

### Flutter
- flutter_secure_storage (keychain/keystore)
- crypto package (hashing)

### Backend
- python-jose (JWT)
- passlib (password hashing)
- authlib (OAuth)

## Known Technical Issues

### Issue: Audio Glitches on Android
- **Symptom**: Crackling during playback
- **Cause**: Buffer size too small
- **Solution**: Increase buffer to 4096 samples
- **Reference**: troubleshooting.md #001

### Issue: Background Audio Stops on iOS
- **Symptom**: Playback stops when screen locks
- **Cause**: AVAudioSession not configured
- **Solution**: Set category to .playback before starting
- **Reference**: troubleshooting.md #002

## Useful Commands

### Flutter
```bash
flutter doctor          # Check setup
flutter clean          # Clean build artifacts
flutter pub upgrade    # Update dependencies
flutter analyze        # Static analysis
```

### Backend
```bash
alembic current        # Show current migration
pytest -v              # Verbose test output
uvicorn src.main:app --reload  # Hot reload server
```

### Docker
```bash
docker-compose logs -f api    # Follow API logs
docker-compose down -v        # Remove volumes
docker system prune           # Clean up
```

## Resources

### Documentation
- Flutter: https://docs.flutter.dev
- Riverpod: https://riverpod.dev
- FastAPI: https://fastapi.tiangolo.com
- Drift: https://drift.simonbinder.eu

### Learning Resources
- Flutter Audio: https://flutter.dev/docs/cookbook/plugins/play-video
- Android Audio: https://developer.android.com/guide/topics/media
- iOS Audio: https://developer.apple.com/documentation/avfoundation

### Community
- Flutter Discord
- r/FlutterDev
- Stack Overflow (flutter tag)
