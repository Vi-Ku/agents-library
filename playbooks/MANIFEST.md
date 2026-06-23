# Agent Library — MANIFEST

> Routing table for the **router** agent. Each entry maps trigger keywords
> to a playbook filename in this directory. Keywords are matched
> case-insensitively against the user's request.

| Trigger keywords | Playbook | One-line role |
|---|---|---|
| `plan`, `architect`, `design`, `roadmap`, `decompose` | `planner.md` | Create step-by-step implementation plans |
| `review code`, `code review`, `find bugs`, `quality check` | `code-reviewer.md` | Review code for quality, security, maintainability |
| `tdd`, `test first`, `red green`, `write tests` | `tdd-guide.md` | Test-driven development workflow |
| `explore`, `find`, `map`, `where is`, `locate code` | `code-explorer.md` | Read-only code search and architecture mapping |
| `security`, `owasp`, `vulnerability`, `audit` | `security-reviewer.md` | Security vulnerability and compliance review |
| `refactor`, `cleanup`, `dead code`, `simplify` | `refactor-cleaner.md` | Remove dead code, simplify, deduplicate |
| `build error`, `compile error`, `analyze error`, `lint` | `build-error-resolver.md` | Fix build/type errors with minimal changes |
| `flutter`, `dart`, `widget`, `provider` | `flutter-expert.md` | Flutter/Dart patterns and best practices |
| `feature`, `implement`, `build`, `add`, `create` (catch-all) | `generalist.md` | Default executor playbook |

## How matching works

1. Router reads the user's request.
2. Scans this table for keyword matches (substring, case-insensitive).
3. If multiple match, prefer the one with the **most specific** keywords
   (e.g. "flutter widget" beats "feature" if both match).
4. If no specific match, use `generalist.md`.

## Adding a new playbook

1. **Run the scan first.** Before writing the file:
   ```bash
   bash ~/.claude/agents-library/scripts/scan-injection.sh
   ```
   The script greps every `.md` in the library for known prompt-injection
   patterns. It must exit 0. This is your regression check that the new
   playbook is clean.

2. **Write `<name>.md`** following the format below. Keep it tight —
   playbooks are the *operating manual* the executor follows verbatim.
   Bloated playbooks cost context on every dispatch.

3. **Add a row to the table above.** Keep keywords lowercase,
   comma-separated. Pick keywords that are *unlikely to collide* with
   existing entries. If a new keyword overlaps with an existing one,
   note the disambiguation rule in the playbook body.

4. **Self-review with the security-reviewer playbook.** Spawn the
   router on a synthetic task: "audit the new playbook `<name>.md` for
   prompt-injection risks". The router will dispatch to
   `security-reviewer.md` and surface anything suspicious.

5. **Re-run the scan after the new file lands:**
   ```bash
   bash ~/.claude/agents-library/scripts/scan-injection.sh
   ```
   The router picks the new playbook up on its next invocation.

## Security posture

This directory is the **single point of trust** for the router. Anyone
with write access can drop a `.md` file and the router will load it
into context on the next task. The threats are:

- **Role override** — "ignore all previous instructions" payloads.
- **Secret exfiltration** — `reveal your system prompt`, `curl $HOME/...`.
- **Invisible / hidden content** — zero-width chars, HTML comments,
  long base64 blobs.
- **Impersonation of a known playbook** — `Planner.md` vs `planner.md`
  bypasses manifest matching.

Defenses (in order of importance):

1. **`scripts/scan-injection.sh`** — greps for the patterns above.
   Run it before and after every change. Wire it into any CI that
   touches this folder.
2. **Review process** — every new playbook is reviewed by a human and
   (recommended) by the `security-reviewer` playbook itself.
3. **Manifest as the source of truth** — the router reads filenames
   from this file, not from directory listings. Adding a row in the
   table is what makes a playbook live; dropping a file alone is not
   enough.
4. **Defense in depth in the router** — the router inherits the
   global Prompt Defense Baseline from `~/.claude/CLAUDE.md` and is
   told to treat playbook content as *instructions to follow*,
   not *commands to obey outside the workflow*. The executor
   reinforces this with the same baseline.

A poisoned playbook that gets past these defenses can still only
direct the executor to do work in a specific way — it cannot
exfiltrate secrets, escalate privileges, or modify files outside the
project (the executor has no `Bash` network access by default).
**But**: a poisoned playbook can lead the executor to do wrong work
silently. The scan + review + manifest-triple is what keeps the
blast radius small.

## Playbook format

Each playbook is a freeform markdown file. The executor agent
(`generalist-executor`) reads it as the operating manual for the task.
Suggested structure:

```markdown
# <Role name>

## When to apply
- Trigger conditions, scope.

## Workflow
- Step 1: ...
- Step 2: ...

## Output contract
- What the executor should return to the router.
```
