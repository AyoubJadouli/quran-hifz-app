# Flutter Clean Architecture Rules

## Layer Dependency Rule

**CRITICAL**: Dependencies flow INWARD only:
```
Presentation → Application → Domain ← Core (Infrastructure)
```

## Domain Layer (Pure Dart)

### Absolute Rules
- ✅ ONLY `dart:*` imports allowed
- ✅ All business logic lives here
- ✅ Immutable entities with value objects
- ❌ NO Flutter imports (`package:flutter/*`)
- ❌ NO external packages
- ❌ NO platform-specific code

### File Organization
```
domain/
├── entities/          # Business objects (Chunk, Recording, Ayah)
├── value_objects/     # Validated types (AyahRange, RepetitionConfig)
├── repositories/      # Interfaces only (no implementations)
├── services/          # Pure business logic
└── failures/          # Error types (sealed classes)
```

### Failure Handling
Use `Either<Failure, T>` for all fallible operations:

```dart
// Domain interface
abstract class ChunkRepository {
  Future<Either<Failure, Chunk>> getById(String id);
  Future<Either<Failure, List<Chunk>>> getAll();
  Future<Either<Failure, void>> save(Chunk chunk);
}
```

## Application Layer (Orchestration)

### Responsibilities
- Coordinate domain objects
- Manage state with Riverpod
- Handle async operations
- Transform failures to UI-friendly errors

### File Organization
```
application/
└── feature_name/
    ├── providers/     # Riverpod state
    └── use_cases/     # Single-responsibility actions
```

### Use Case Pattern
```dart
class CreateChunk {
  final ChunkRepository _repository;
  
  CreateChunk(this._repository);
  
  Future<Either<Failure, Chunk>> execute(CreateChunkParams params) async {
    try {
      // 1. Validate input (or use value objects)
      // 2. Call domain logic
      // 3. Persist via repository
      // 4. Return result
    } catch (e) {
      return left(UnexpectedFailure(e.toString()));
    }
  }
}
```

### Riverpod Provider Types
- **Provider**: Dependencies, read-only values
- **StateProvider**: Simple mutable state
- **StateNotifierProvider**: Complex state with logic
- **AsyncNotifierProvider**: Async state with updates
- **FutureProvider**: One-time async data

## Presentation Layer (UI Only)

### Rules
- ✅ Only UI concerns (widgets, screens, theme)
- ✅ Use ConsumerWidget for Riverpod
- ✅ Const constructors wherever possible
- ✅ Extract reusable widgets
- ❌ NO business logic
- ❌ NO direct repository access
- ❌ NO database calls

### AsyncValue Pattern
```dart
final chunkAsync = ref.watch(chunkProvider);

return chunkAsync.when(
  data: (chunk) => ChunkWidget(chunk: chunk),
  loading: () => LoadingIndicator(),
  error: (err, _) => ErrorDisplay(failure: err as Failure),
);
```

## Core Layer (Infrastructure)

### Responsibilities
- Implement domain interfaces (repositories)
- Database access (Drift)
- Network calls (Dio/HTTP)
- Platform channels (audio engine)
- File storage

### Repository Implementation Pattern
```dart
class ChunkRepositoryImpl implements ChunkRepository {
  final AppDatabase _db;
  
  @override
  Future<Either<Failure, Chunk>> getById(String id) async {
    try {
      final entity = await _db.chunkDao.findById(id);
      if (entity == null) {
        return left(NotFoundFailure('Chunk not found'));
      }
      return right(entity.toDomain());
    } on SqliteException catch (e) {
      return left(DatabaseFailure(e.message));
    } catch (e) {
      return left(UnexpectedFailure(e.toString()));
    }
  }
}
```

## File Naming Conventions

- Screens: `*_screen.dart` (e.g., `playback_screen.dart`)
- Widgets: `descriptive_widget.dart` (e.g., `waveform_visualizer.dart`)
- Providers: `*_provider.dart` (e.g., `playback_provider.dart`)
- Use Cases: `verb_noun.dart` (e.g., `start_playback.dart`, `create_chunk.dart`)
- Repositories: `*_repository.dart`
- Entities: `noun.dart` (e.g., `chunk.dart`, `recording.dart`)

## Testing Requirements

- **Domain**: 100% coverage (pure logic, easy to test)
- **Application**: 80%+ coverage (use cases, providers)
- **Presentation**: Widget tests for critical UI
- **Integration**: E2E tests for critical flows

## Critical Don'ts

❌ NEVER import Flutter in domain layer
❌ NEVER put business logic in widgets
❌ NEVER access database/network from presentation
❌ NEVER throw exceptions in use cases (use Either)
❌ NEVER skip const constructors

## Common Patterns

### Value Objects with Validation
```dart
class AyahRange {
  final int start;
  final int end;
  
  AyahRange._(this.start, this.end);
  
  factory AyahRange.create(int start, int end) {
    if (end < start) throw RangeFailure('Invalid range');
    if (start < 1 || end > 6236) throw RangeFailure('Out of bounds');
    return AyahRange._(start, end);
  }
}
```

### Immutable Entities
```dart
class Chunk {
  final String id;
  final int startVerse;
  final int endVerse;
  
  const Chunk({required this.id, required this.startVerse, required this.endVerse});
  
  Chunk copyWith({String? id, int? startVerse, int? endVerse}) {
    return Chunk(
      id: id ?? this.id,
      startVerse: startVerse ?? this.startVerse,
      endVerse: endVerse ?? this.endVerse,
    );
  }
}
```

## Required Packages

```yaml
dependencies:
  flutter_riverpod: ^2.4.0
  fpdart: ^1.1.0  # For Either
  drift: ^2.14.0  # Database
  
dev_dependencies:
  flutter_test:
  mockito: ^5.4.0
  build_runner: ^2.4.0
```

---

**Remember**: Clean Architecture is about SEPARATION OF CONCERNS. Each layer has a clear purpose. Never violate the dependency rule!
