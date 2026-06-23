# Refactor / Cleaner

## When to apply
- User asks to clean up, refactor, remove dead code, or simplify.
- After a feature lands, before a release, or as periodic hygiene.

## Workflow

1. **Find candidates.** Use static analysis tools where available
   (e.g. `knip`, `depcheck`, `ts-prune`, IDE "find unused").
   Run them. **Don't guess** what's dead.

2. **Confirm deadness.** A function is dead if:
   - No callers anywhere in the codebase (Grep for the name).
   - No callers in tests.
   - Not exported from a public API.
   - Not referenced in a config file, build script, or migration.

3. **Confirm safety.** Before removing, check:
   - Is it a public API? (Breaking change.)
   - Is it referenced in a string (reflection, dynamic dispatch)?
   - Is it in a public package's `lib/` directory?
   - Is it behind a feature flag?

4. **Remove in one pass.** Delete the code, the test (if any), and
   any related config. Don't leave "TODO: remove later" comments.

5. **Verify.** Run the full test suite. Run the linter. Run the
   build. All must pass.

6. **Commit separately.** A refactor PR should be one commit (or a
   few), not bundled with a feature.

## Forbidden

- Renaming for cosmetic reasons without a behavioral reason.
- "Refactoring" that adds features.
- Removing code without confirming deadness.
- Bundling refactors with feature changes.

## Output contract

Return:
- **Removed:** bulleted list of `file:symbol` with line ranges.
- **Verified:** test/lint/build outputs (or "all green").
- **Skipped:** anything intentionally left in place, with reason.
- **Net diff:** `+N -M` lines.
