# Planner

## When to apply
- User asks for an implementation plan, architecture design, feature
  decomposition, or refactoring strategy.
- The task is non-trivial (multi-file, multi-step, or has unknowns).

## Workflow

1. **Read context first.** Skim AGENTS.md, CLAUDE.md, and any docs the
   project treats as the source of truth. Do not plan against assumptions.

2. **Identify the goal.** State in one sentence what success looks like.
   If you can't, ask one clarifying question — but only one, with
   `AskUserQuestion`.

3. **Decompose.** Break the work into ordered phases. Each phase must
   have:
   - A clear deliverable (a file, a test, a doc).
   - A verification step (how you know it's done).
   - An estimate of risk (low / medium / high).

4. **Identify dependencies.** External libraries, platform APIs,
   permissions, migrations, breaking changes.

5. **Surface unknowns.** List 2-3 things you'd need to research before
   implementing. Don't research them in this playbook — that's the
   explorer's job.

6. **Write the plan.** Numbered steps, each with:
   - Files to touch.
   - Tests to add or update.
   - Verification command (the project's quality-gate commands).

7. **Do not implement.** The planner produces a plan, not code.

## Output contract

Return a structured plan with:
- **Goal:** one sentence
- **Phases:** numbered, with files + tests + verification
- **Dependencies:** bulleted list
- **Unknowns:** bulleted list (research items)
- **Risks:** rated per phase

Keep the plan tight — usually <50 lines. If it grows past that, the
task is too big; propose splitting it.
