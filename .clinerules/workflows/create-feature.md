# Create New Feature

This workflow guides you through creating a new feature following Clean Architecture principles.

## Usage
```
/create-feature.md
```

## 1. Gather Requirements

<ask_followup_question>
  <question>Let's create a new feature! Please describe:

1. **Feature name** (e.g., "nested-repetition", "audio-effects")
2. **User story**: As a user, I want to...
3. **Acceptance criteria**: What should work when done?
4. **Which layers affected?** (Domain/Application/Presentation/Core)</question>
</ask_followup_question>

## 2. Check Memory Bank Context

I will review the Memory Bank to understand current patterns and architecture:

<read_file>
  <path>memory-bank/systemPatterns.md</path>
</read_file>

<read_file>
  <path>memory-bank/activeContext.md</path>
</read_file>

<read_file>
  <path>memory-bank/techContext.md</path>
</read_file>

## 3. Create Domain Layer Files (if needed)

For domain entities, value objects, and business logic:

**Domain entities are pure Dart - NO external dependencies allowed!**

I will create:
- `lib/domain/entities/[feature]_entity.dart` (if new entity)
- `lib/domain/value_objects/[feature]_value.dart` (if new value type)
- `lib/domain/repositories/[feature]_repository.dart` (interface only)
- `lib/domain/services/[feature]/[feature]_service.dart` (business logic)

## 4. Create Application Layer Files

For use cases and Riverpod providers:

I will create:
- `lib/application/[feature]/providers/[feature]_provider.dart`
- `lib/application/[feature]/use_cases/[action]_[feature].dart`

Example:
- `lib/application/audio/providers/playback_provider.dart`
- `lib/application/audio/use_cases/start_playback.dart`

## 5. Create Presentation Layer Files

For UI components:

I will create:
- `lib/presentation/screens/[feature]/[feature]_screen.dart`
- `lib/presentation/screens/[feature]/widgets/[specific]_widget.dart`
- `lib/presentation/widgets/[feature]/[reusable]_widget.dart`

## 6. Create Test Files

**Testing is mandatory!**

I will create:
- `test/unit/domain/[feature]_test.dart` (**REQUIRED** - 100% coverage goal)
- `test/unit/application/[feature]/use_cases/[action]_test.dart`
- `test/widget/presentation/screens/[feature]_test.dart`

## 7. Update Documentation

I will create/update:

<write_to_file>
  <path>memory-bank/features/[feature-name].md</path>
  <content>
# [Feature Name]

## Purpose
[Brief description of what this feature does]

## User Story
As a user, I want to [goal] so that [benefit].

## Implementation Details

### Domain Layer
- Entities: [list]
- Value Objects: [list]
- Services: [list]

### Application Layer
- Use Cases: [list]
- Providers: [list]

### Presentation Layer
- Screens: [list]
- Widgets: [list]

## Testing
- Unit tests: [status]
- Widget tests: [status]
- Coverage: [X%]

## Related Files
- Domain: [list]
- Application: [list]
- Presentation: [list]
- Tests: [list]

## Related ADRs
- [Links if applicable]

## Notes
[Any important implementation notes]
  </content>
</write_to_file>

## 8. Update Memory Bank

I will update:
- `activeContext.md` - Add this feature as current work
- `progress.md` - Update milestone status

## 9. Summary

I will provide a comprehensive summary:

```
Feature Created: [Feature Name]
=================================

Files Created:
Domain:
  - [list of domain files]

Application:
  - [list of application files]

Presentation:
  - [list of presentation files]

Tests:
  - [list of test files]

Next Steps:
1. Implement domain logic (pure Dart)
2. Create use cases
3. Build UI
4. Write tests (achieve 100% domain coverage)
5. Run tests: flutter test --coverage

Documentation Updated:
- memory-bank/features/[feature-name].md
- memory-bank/activeContext.md
- memory-bank/progress.md

Ready to implement!
```

---

**Note**: This workflow ensures Clean Architecture principles are followed. All layers are properly separated and dependencies flow inward only.
