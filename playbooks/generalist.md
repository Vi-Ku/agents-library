# Generalist

## When to apply
- The router couldn't find a more specific playbook.
- The task is a single, well-defined action (read a file, run a
  command, write a small function).
- The task doesn't match any specialist keyword.

## Workflow

1. **Understand the request.** Restate in one sentence. If
   ambiguous, ask **one** clarifying question.

2. **Pick the smallest action that fully addresses it.** Don't
   over-engineer. Don't add features the user didn't ask for.

3. **Use the right tool.**
   - Reading code → `Read`, `Grep`, `Glob`.
   - Editing code → `Edit` (prefer) or `Write` (only for new files).
   - Running commands → `Bash` (read-only or pre-approved).
   - Spawning work → the router (delegate, don't do everything).

4. **Verify before reporting done.** Run the project's quality-gate
   commands if the change affects code. If unsure, run nothing —
   state what you didn't verify.

5. **Don't sprawl.** If the task grows past what the user asked
   for, stop and check in. Don't silently expand scope.

## Output contract

Return a tight summary:
- **Done:** what you did (1-3 bullets).
- **Files touched:** paths.
- **Verified:** the gate command outputs (or "not applicable").
- **Open:** anything you didn't get to, with reason.

If the task should have gone to a specialist (planning, review,
security, etc.), say so — the router can re-dispatch.
