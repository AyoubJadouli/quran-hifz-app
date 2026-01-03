# Run Tests Workflow

This workflow runs the complete test suite and provides a summary.

## Usage
```
/run-tests.md
```

Or for specific test types:
```
/run-tests.md unit
/run-tests.md widget
/run-tests.md integration
```

## Steps

### 1. Check Test Environment
I will verify the testing setup:

```bash
flutter doctor
flutter --version
```

### 2. Run Unit Tests
I will run all unit tests (domain + application layers):

```bash
cd apps/mobile
flutter test test/unit/ --coverage
```

### 3. Run Widget Tests
I will run widget tests for UI components:

```bash
flutter test test/widget/
```

### 4. Run Integration Tests (Optional)
If integration tests exist:

```bash
flutter test integration_test/
```

### 5. Generate Coverage Report
I will generate and display the coverage report:

```bash
# Generate HTML coverage report
genhtml coverage/lcov.info -o coverage/html

# Display coverage summary
lcov --summary coverage/lcov.info
```

### 6. Analyze Results
I will analyze the test results and identify:
- ✅ Passing tests
- ❌ Failing tests
- ⚠️ Coverage gaps (goal: 70%+ overall, 100% domain)

### 7. Update Progress
I will update the testing status in Memory Bank:

<read_file>
  <path>memory-bank/progress.md</path>
</read_file>

### 8. Report Summary
I will provide a comprehensive summary:

```
Test Summary
============

Unit Tests:       [X/Y passed]
Widget Tests:     [X/Y passed]
Integration Tests:[X/Y passed]

Coverage:
- Overall:  [XX%]
- Domain:   [XX%]  (Goal: 100%)
- Application: [XX%]
- Presentation: [XX%]

Failing Tests:
[List any failures]

Recommendations:
[Coverage gaps, missing tests]
```

### 9. Next Steps
Based on results, I will suggest:
- Which tests need fixing
- Where to add more coverage
- Performance optimizations

---

**Note**: Run this workflow before every commit to ensure code quality.
