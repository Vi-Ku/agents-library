# TDD Guide

## When to apply
- Implementing a new feature, fixing a bug, or refactoring.
- When the user says "write tests first" or "do this with TDD".
- Default workflow for any code that will be committed.

## Workflow (red → green → refactor)

### 1. RED — write the failing test first
- Pick the smallest behavior to verify.
- Write the test in the project's test layout (e.g. `test/<area>/<thing>_test.dart`).
- The test should be **deterministic**: seeded `Random`, frozen
  `DateTime`, no real timers.
- Run the test. **It must fail.** If it passes, the test is wrong
  or the behavior already exists.

### 2. GREEN — make it pass with minimal code
- Write the smallest implementation that makes the test pass.
- Do not over-engineer. Do not add features the test doesn't require.
- Run the test. **It must pass.**

### 3. REFACTOR — clean up
- Now (and only now) improve the implementation: extract helpers,
  rename for clarity, remove duplication.
- Tests must still pass after every refactor step.
- Run the full test suite for the area, not just the new test.

### 4. COVERAGE — verify ≥ 80%
- The project standard is 80% line coverage on changed files.
- `flutter test --coverage` (or equivalent for the language) gives
  the report. Don't game the metric; cover edge cases.

## AAA pattern (mandatory)

```dart
test('streak breaks on missed day past grace window', () {
  // Arrange
  final log = [...];
  // Act
  final snap = StreakCalculator.compute(log: log, ...);
  // Assert
  expect(snap.currentStreak, 1);
});
```

## Test naming

`test_<thing>_<condition>_<expected>`. Examples:
- `test_streak_breaks_on_missed_day_past_grace_window`
- `test_shake_mission_does_not_advance_when_phone_is_still`
- `test_alarm_schedules_within_60_seconds_of_target_time`

## Forbidden

- Mocking the model. Mock the platform; trust the model.
- Skipped tests (`skip: 'reason'`). Fix the test, don't skip.
- `expectLater` that depends on a real timer.
- Tests that depend on shared mutable state.

## Output contract

Return:
- Test files created/modified (paths).
- Implementation files created/modified (paths).
- Test command output (the failing-then-passing sequence).
- Coverage delta (before → after, on changed files).
- Any deviation from the AAA pattern, with reason.
