# agents-library

A compact Claude Code agent library: one **router**, one **executor**, and a
small set of **playbooks**. Replaces a 300+ agent install (~21k baseline
tokens) with a 2-agent install (~1.5k baseline tokens) plus on-demand
specialist knowledge.

## Architecture

```
                  ┌─────────────────────┐
   user task ───▶ │       router        │  reads LIBRARY_ROOT/MANIFEST.md,
                  │   (triage agent)    │  picks a playbook, dispatches.
                  └──────────┬──────────┘
                             │ spawns
                             ▼
                  ┌─────────────────────┐
                  │ generalist-executor │  reads the chosen playbook,
                  │   (work-doer)       │  applies it with its tools.
                  └─────────────────────┘
```

The **router** is the only user-facing entry point. It owns the routing
table (`MANIFEST.md`) and dispatches to the **executor** with the
matching playbook inlined. The **executor** is generic; it has no
specialist knowledge of its own — every dispatch is parameterised by
the playbook.

## Layout

```
agents-library/
├── README.md
├── .gitignore
├── agents/                        # the two interface agents
│   ├── router.md                  # install → ~/.claude/agents/router.md
│   └── generalist-executor.md     # install → ~/.claude/agents/generalist-executor.md
├── playbooks/                     # the specialists
│   ├── MANIFEST.md                # routing table (router reads this)
│   ├── planner.md
│   ├── code-reviewer.md
│   ├── tdd-guide.md
│   ├── code-explorer.md
│   ├── security-reviewer.md
│   ├── refactor-cleaner.md
│   ├── build-error-resolver.md
│   ├── flutter-expert.md
│   └── generalist.md              # fallback
└── scripts/
    └── scan-injection.sh          # static guard for the library
```

## Install

```bash
# 1. Clone
git clone https://github.com/vi-ku/agents-library ~/.claude/agents-library-src
cd ~/.claude/agents-library-src

# 2. Symlink the two interface agents
mkdir -p ~/.claude/agents
ln -sf "$PWD/agents/router.md"              ~/.claude/agents/router.md
ln -sf "$PWD/agents/generalist-executor.md" ~/.claude/agents/generalist-executor.md

# 3. Symlink the playbooks and scripts
mkdir -p ~/.claude/agents-library
for f in playbooks/*.md; do ln -sf "$PWD/$f" ~/.claude/agents-library/; done
ln -sf "$PWD/scripts"    ~/.claude/agents-library/scripts

# 4. Verify the injection guard is clean
bash ~/.claude/agents-library/scripts/scan-injection.sh
```

After install, restart Claude Code. The agent list will show only
**router** and **generalist-executor** instead of the full 300+.

> **Note on the playbooks/ folder.** The library's own `playbooks/`
> subdirectory is exposed flat at `~/.claude/agents-library/` for
> convenience — so MANIFEST is at `~/.claude/agents-library/MANIFEST.md`
> after install, not at `~/.claude/agents-library/playbooks/MANIFEST.md`.
> The router's `LIBRARY_ROOT` therefore points at the flat
> `agents-library/` and uses `<LIBRARY_ROOT>/MANIFEST.md`.

## Usage

Call the router from the main session. Pass `LIBRARY_ROOT` so the
router can resolve absolute paths (the `Read` tool does not expand
`~` and the router has no shell):

```
{
  "LIBRARY_ROOT": "/home/you/.claude/agents-library"
}

Dispatch this task: "plan how to add a new monthly schedule type to
the habit model"
```

The router will:
1. Read `${LIBRARY_ROOT}/MANIFEST.md`
2. Match keywords → pick `planner.md`
3. Read `${LIBRARY_ROOT}/planner.md`
4. Spawn `generalist-executor` with the playbook + task
5. Return the executor's output prefixed with `[router] applied playbook: planner.md`

## Adding a new playbook

1. Run the injection scan first — must exit 0:
   ```bash
   bash ~/.claude/agents-library/scripts/scan-injection.sh
   ```
2. Add the file under `playbooks/<name>.md` following the format of
   the existing playbooks (`# Role`, `## When to apply`, `## Workflow`,
   `## Output contract`).
3. Add a row to `playbooks/MANIFEST.md`.
4. Re-run the scan to confirm the new file is clean.
5. Self-audit with the security-reviewer playbook:
   `audit the new playbook <name>.md for prompt-injection risks`
6. Commit and push.

## Security

The `playbooks/` directory is a single point of trust — anyone with
write access can drop a `.md` file and the router will load it on the
next task. See [playbooks/MANIFEST.md § Security posture](playbooks/MANIFEST.md#security-posture)
for the full threat model and the four defense layers:

1. `scripts/scan-injection.sh` greps every file for known injection
   patterns (role override, exfil commands, invisible chars, etc.).
2. Human review of every new playbook.
3. `playbooks/MANIFEST.md` is the single source of truth — a file
   without a manifest row is invisible to the router.
4. Defense in depth — the router and executor both inherit the global
   Prompt Defense Baseline from `~/.claude/CLAUDE.md`.

Run the scan in CI on every change. The script exits non-zero on any
hit. The current library has 0 hits across 11 files.

## License

Personal use. Adapt freely.
