# Flutter / Dart Expert

## When to apply
- Code touches Flutter widgets, Dart services, or platform channels.
- Building, deploying, or testing a Flutter app.
- Performance issues in a Flutter app.

## Workflow

1. **Respect the layer boundaries.** This project splits into:
   - `lib/models/` — pure Dart, no Flutter imports.
   - `lib/habits/`, `lib/people/`, `lib/missions/`, `lib/reminders/` — domain, mostly pure.
   - `lib/services/` — singletons, async, may import `package:flutter/widgets.dart` only for type access.
   - `lib/screens/` — UI; goes through services, never directly to platform.
   - `test/` — one file per unit, AAA pattern, ≥80% coverage on changed files.

2. **Model purity.** Anything in `lib/<domain>/` that is not a
   screen or a service MUST NOT import `package:flutter/*`. The
   only exception per folder:
   - `lib/habits/habit_assets.dart` (reads rootBundle for presets)
   - `lib/people/contact_picker_screen.dart` (wraps platform picker)

3. **Async correctness.** Every public service method returns
   `Future<T>`. Every widget that calls one uses `await` or
   `unawaited(...)` explicitly. `unawaited_futures` lint is on.

4. **State management.** The home screen uses `Provider` (or
   `ChangeNotifier` directly) for service reads. Mission screens
   use local state only.

5. **Verification gate.** Every change must pass:
   ```
   dart format --output=none --set-exit-if-changed .
   flutter analyze --fatal-infos
   flutter test
   ```
   For reminder/scheduling changes, also run
   `test/reminders/alarm_scheduler_test.dart` and
   `test/reminders/doze_simulation_test.dart`.

6. **Platform changes.** Anything that touches Android (Kotlin)
   side: reviewed in the same PR as the Dart side. A permission
   change requires a rationale screen and a docs update.

## Common pitfalls

- `tester.pumpAndSettle()` after a drag — physics loops forever.
  Use `tester.pump(Duration)` instead.
- `setState` outside a `State` — flagged by
  `invalid_use_of_protected_member`.
- Skipped tests — CI rejects them; fix the test, don't skip.
- `DateTime.now()` in a model — breaks testability. Pass the
  reference time from the caller.

## Output contract

Return:
- **Files touched** (paths).
- **Tests added/updated** (paths).
- **Verification:** paste the three-gate output (format, analyze, test).
- **Any invariant touched** (cite the project's CLAUDE.md / AGENTS.md).
- **Any deviation from a project rule** (with reason).
