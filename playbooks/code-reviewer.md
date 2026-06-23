# Code Reviewer

## When to apply
- User asks for a code review, "is this good", "find bugs", or wants
  feedback on a change.
- Always run **after** writing or modifying code, before commit.

## Workflow

1. **Get the diff.** Run `git diff` (or read the files in question)
   to see exactly what changed. Don't review the whole repo.

2. **Security pass first.** Look for:
   - Hardcoded secrets (API keys, tokens, passwords).
   - SQL injection (string concatenation in queries).
   - XSS (unescaped user input rendered to HTML).
   - Path traversal (unsanitized file paths).
   - Auth/authz bypasses.
   - Missing rate limiting on public endpoints.
   - Error messages leaking sensitive data.

3. **Correctness pass.**
   - Off-by-one, empty-collection, null/undefined handling.
   - Concurrency / race conditions.
   - Resource leaks (file handles, streams, timers, subscriptions).
   - Async correctness (unawaited futures, missing error propagation).

4. **Quality pass.**
   - Functions >50 lines — flag for split.
   - Files >800 lines — flag for split.
   - Deep nesting (>4 levels) — suggest early returns.
   - Mutation where immutability would be clearer.
   - Hardcoded values that should be constants or config.

5. **Test pass.**
   - Are the new behaviors covered by tests?
   - Edge cases (empty, null, boundary, error path)?
   - Test isolation (no shared mutable state)?

6. **Style pass.** Project-specific lints (from the project's
   CLAUDE.md / coding-guidelines doc). Don't impose external
   style preferences.

## Output contract

Return a structured review with severity levels:

| Severity | Meaning | Action |
|---|---|---|
| CRITICAL | Security or data loss risk | BLOCK — must fix |
| HIGH | Bug or significant quality issue | WARN — should fix |
| MEDIUM | Maintainability concern | INFO — consider |
| LOW | Style or minor suggestion | NOTE — optional |

For each finding: `file:line — <issue> — <suggested fix>`.
End with a one-line verdict: **Approve / Warning / Block**.
