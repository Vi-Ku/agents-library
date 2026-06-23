# Build Error Resolver

## When to apply
- Build, compile, type-check, or lint failure.
- Test framework errors that aren't assertion failures.
- Dependency resolution errors (`pub get`, `npm install`, etc.).

## Workflow

1. **Read the full error.** Don't skim. The first line is rarely the
   cause; the last line is usually the symptom. Look for:
   - File and line number.
   - The exact symbol/identifier the error references.
   - Whether it's a syntax, type, import, or runtime error.

2. **Reproduce.** If the error isn't deterministic, identify what
   triggers it. If it's already failing 100%, skip this step.

3. **Isolate the minimal diff to fix.** The fix should be:
   - As small as possible.
   - Touching as few files as possible.
   - Not introducing new patterns (no rewrites).

4. **Apply the fix.** Edit, don't rewrite. If the fix is large,
   the underlying design is the problem — escalate to the planner.

5. **Verify.** Run the failing command again. Run the full test
   suite for the affected area. Run the linter.

6. **Don't expand scope.** A build error is not an invitation to
   refactor. Fix the build, commit, move on.

## Forbidden

- Disabling linting to silence errors.
- Adding `// @ts-ignore`, `// ignore_for_file`, `# noqa` without
  a comment explaining why.
- "Fixing" the test by deleting it.
- Modifying build config (tsconfig, pubspec, etc.) to hide errors.

## Output contract

Return:
- **Error:** original error text (one line).
- **Root cause:** one sentence.
- **Fix:** the diff (one hunk if possible).
- **Verification:** build/test/lint output (all green).
- **Side effects:** anything the fix changes besides the error.
