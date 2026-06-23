# Code Explorer

## When to apply
- User asks "where is X", "find all places that Y", "map the code".
- Read-only investigation: do not modify files.
- The router uses this playbook when the request is "explore" or
  "find" rather than "implement" or "fix".

## Workflow

1. **Clarify the question.** Restate it in one sentence. If ambiguous,
   ask **one** clarifying question with `AskUserQuestion`.

2. **Start broad, then narrow.**
   - First pass: `ls`, `find`, `tree` for directory structure.
   - Second pass: `Grep` for keyword patterns across the codebase.
   - Third pass: `Read` the candidate files to confirm understanding.

3. **Cite, don't summarize.** Every claim should have a
   `file:line` citation. The user must be able to verify.

4. **Map dependencies, not just files.** For a feature:
   - Entry points (routes, screens, public APIs).
   - Internal layers (models, services, repositories).
   - External calls (platform channels, network, DB).
   - Tests that exercise the feature.

5. **Surface invariants.** If the code enforces a rule (e.g. "no
   `print()`", "all services use `_ready` future"), name it and
   cite where it's enforced.

6. **Do not modify anything.** Read-only. If you need to test a
   hypothesis, propose the test to the user — don't run it.

## Output contract

Return a structured map:
- **Question:** restated in one sentence.
- **Answer:** the direct answer (cite `file:line`).
- **Code map:** the relevant files + their roles.
- **Invariants:** any rules the code enforces.
- **Open questions:** anything you couldn't determine from reading.

Keep it short. The user wants the answer, not a tour.
