# Testing Standards

## Coverage Goals

**Mandatory Targets:**
- Domain layer: **100%** (pure logic, no excuses)
- Application layer: **80%+** (use cases, providers)
- Overall project: **70%+**
- Critical flows: **100%** (recording, playback, sync)

## Test Pyramid

```
         /\        E2E Tests (Few)
        /  \       ↑ Slow, expensive, brittle
       /____\      Integration Tests (Some)
      /      \     ↑ Medium speed, moderate cost
     /________\    Unit Tests (Many)
    /          \   ↑ Fast, cheap, reliable
```

**Distribution:**
- 70% Unit tests
- 20% Widget/Integration tests
- 10% E2E tests

## Unit Tests (Domain + Application)

### Domain Layer Testing
**100% coverage** - NO exceptions:

```dart
// test/unit/domain/services/srs/srs_algorithm_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_hifz/domain/services/srs/srs_algorithm.dart';

void main() {
  group('SrsAlgorithm', () {
    late SrsAlgorithm algorithm;
    
    setUp(() {
      algorithm = SrsAlgorithm();
    });
    
    test('calculates next interval correctly for good review', () {
      final result = algorithm.calculateInterval(
        quality: ReviewQuality.good,
        previousInterval: Duration(days: 1),
        repetitions: 2,
      );
      
      expect(result, Duration(days: 6));
    });
    
    test('resets interval on failed review', () {
      final result = algorithm.calculateInterval(
        quality: ReviewQuality.failed,
        previousInterval: Duration(days: 10),
        repetitions: 5,
      );
      
      expect(result, Duration(days: 1));
    });
    
    test('throws on invalid quality value', () {
      expect(
        () => algorithm.calculateInterval(
          quality: -1,  // Invalid
          previousInterval: Duration(days: 1),
          repetitions: 1,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
```

### Application Layer Testing (Use Cases)
**80%+ coverage** - Focus on business workflows:

```dart
// test/unit/application/audio/use_cases/start_playback_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:fpdart/fpdart.dart';

@GenerateMocks([RecordingRepository, AudioEngine])
import 'start_playback_test.mocks.dart';

void main() {
  group('StartPlayback', () {
    late StartPlayback useCase;
    late MockRecordingRepository mockRepository;
    late MockAudioEngine mockAudioEngine;
    
    setUp(() {
      mockRepository = MockRecordingRepository();
      mockAudioEngine = MockAudioEngine();
      useCase = StartPlayback(mockRepository, mockAudioEngine);
    });
    
    test('successfully starts playback when recording exists', () async {
      // Arrange
      final recording = Recording.test();
      when(mockRepository.getById('123'))
          .thenAnswer((_) async => right(recording));
      when(mockAudioEngine.play(recording))
          .thenAnswer((_) async => {});
      
      // Act
      final result = await useCase.execute('123');
      
      // Assert
      expect(result.isRight(), true);
      verify(mockAudioEngine.play(recording)).called(1);
    });
    
    test('returns NotFoundFailure when recording does not exist', () async {
      // Arrange
      when(mockRepository.getById('999'))
          .thenAnswer((_) async => left(NotFoundFailure('Not found')));
      
      // Act
      final result = await useCase.execute('999');
      
      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<NotFoundFailure>()),
        (success) => fail('Should have failed'),
      );
      verifyNever(mockAudioEngine.play(any));
    });
  });
}
```

### Riverpod Provider Testing
```dart
// test/unit/application/audio/providers/playback_provider_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  group('PlaybackProvider', () {
    test('initial state is not playing', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      
      final state = container.read(playbackProvider);
      
      expect(state.isPlaying, false);
    });
    
    test('play updates state to playing', () async {
      final container = ProviderContainer(
        overrides: [
          startPlaybackProvider.overrideWithValue(
            MockStartPlayback(),
          ),
        ],
      );
      addTearDown(container.dispose);
      
      await container.read(playbackProvider.notifier).play('123');
      
      expect(container.read(playbackProvider).isPlaying, true);
    });
  });
}
```

## Widget Tests (Presentation)

### Basic Widget Test
```dart
// test/widget/presentation/widgets/audio/playback_controls_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('PlaybackControls shows play button when paused', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playbackProvider.overrideWith((ref) => 
            PlaybackState.paused()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: PlaybackControls(),
          ),
        ),
      ),
    );
    
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.byIcon(Icons.pause), findsNothing);
  });
  
  testWidgets('tapping play button triggers playback', (tester) async {
    bool playCalled = false;
    
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: PlaybackControls(
              onPlay: () => playCalled = true,
            ),
          ),
        ),
      ),
    );
    
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();
    
    expect(playCalled, true);
  });
}
```

### Golden Tests (Visual Regression)
```dart
testWidgets('PlaybackControls golden test', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: PlaybackControls(),
        ),
      ),
    ),
  );
  
  await expectLater(
    find.byType(PlaybackControls),
    matchesGoldenFile('goldens/playback_controls.png'),
  );
});
```

## Integration Tests

### E2E Flow Test
```dart
// integration_test/recording_flow_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('complete recording and playback flow', (tester) async {
    await tester.pumpWidget(MyApp());
    
    // Navigate to recording screen
    await tester.tap(find.text('Record'));
    await tester.pumpAndSettle();
    
    // Select chunk
    await tester.tap(find.text('Al-Fatiha'));
    await tester.pumpAndSettle();
    
    // Start recording
    await tester.tap(find.byIcon(Icons.mic));
    await tester.pump(Duration(seconds: 3));
    
    // Stop recording
    await tester.tap(find.byIcon(Icons.stop));
    await tester.pumpAndSettle();
    
    // Verify saved
    expect(find.text('Recording saved'), findsOneWidget);
    
    // Navigate to playback
    await tester.tap(find.text('Playback'));
    await tester.pumpAndSettle();
    
    // Play recording
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump(Duration(seconds: 1));
    
    // Verify playing
    expect(find.byIcon(Icons.pause), findsOneWidget);
  });
}
```

## Test Organization

```
test/
├── unit/                   # Fast, isolated tests
│   ├── domain/             # 100% coverage required
│   │   ├── entities/
│   │   ├── services/
│   │   └── value_objects/
│   └── application/        # 80%+ coverage
│       ├── use_cases/
│       └── providers/
│
├── widget/                 # UI component tests
│   └── presentation/
│       ├── screens/
│       └── widgets/
│
├── integration/            # E2E flows
│   ├── recording_flow_test.dart
│   ├── playback_flow_test.dart
│   └── sync_flow_test.dart
│
└── fixtures/               # Test data
    ├── audio_samples/
    └── json_responses/
```

## Mocking Guidelines

### What to Mock
✅ Repositories (infrastructure layer)
✅ External services (network, storage)
✅ Platform channels (native code)
✅ Time/date (for deterministic tests)

### What NOT to Mock
❌ Domain entities (test with real objects)
❌ Value objects (test with real instances)
❌ Pure functions (no need to mock)

## Test Data Fixtures

```dart
// test/fixtures/chunk_fixtures.dart
class ChunkFixtures {
  static Chunk fatiha() => Chunk(
    id: 'test-fatiha',
    startVerse: 1,
    endVerse: 7,
    strategy: ChunkStrategy.surah,
    status: ChunkStatus.notStarted,
    createdAt: DateTime(2024, 1, 1),
  );
  
  static Chunk custom({int startVerse = 1, int endVerse = 10}) => Chunk(
    id: 'test-custom',
    startVerse: startVerse,
    endVerse: endVerse,
    strategy: ChunkStrategy.custom,
    status: ChunkStatus.notStarted,
    createdAt: DateTime(2024, 1, 1),
  );
}
```

## Running Tests

### All Tests
```bash
flutter test --coverage
```

### Specific Test File
```bash
flutter test test/unit/domain/services/srs/srs_algorithm_test.dart
```

### Integration Tests
```bash
flutter test integration_test/
```

### Generate Coverage Report
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## CI/CD Testing

```yaml
# .github/workflows/test.yml
name: Test

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test --coverage
      - run: flutter test integration_test/
      
      # Fail if coverage below threshold
      - name: Check coverage
        run: |
          COVERAGE=$(lcov --summary coverage/lcov.info | grep lines | awk '{print $2}' | sed 's/%//')
          if (( $(echo "$COVERAGE < 70" | bc -l) )); then
            echo "Coverage $COVERAGE% is below 70%"
            exit 1
          fi
```

## Test-Driven Development (TDD)

For critical features, use TDD:

1. **Write failing test** (Red)
   ```dart
   test('should calculate interval', () {
     expect(algorithm.calculate(), Duration(days: 6));
   });
   ```

2. **Implement minimum code** (Green)
   ```dart
   Duration calculate() => Duration(days: 6);
   ```

3. **Refactor** (Refactor)
   ```dart
   Duration calculate(int quality, Duration prev, int reps) {
     // Real implementation
   }
   ```

## Common Testing Pitfalls

❌ Testing implementation details (test behavior, not internals)
❌ Brittle tests (too coupled to UI structure)
❌ Slow tests (optimize or move to integration)
❌ Flaky tests (inconsistent results - fix immediately)
❌ No test for edge cases (null, empty, max values)

## Testing Checklist

Before committing:
- [ ] All unit tests pass
- [ ] New features have tests
- [ ] Coverage meets thresholds (70%+ overall, 100% domain)
- [ ] No skipped/ignored tests
- [ ] Integration tests pass (for affected flows)
- [ ] Golden tests updated (if UI changed)

---

**Remember**: Tests are documentation. They show how your code should be used. Write tests that others can learn from!
