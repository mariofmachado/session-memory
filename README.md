# session-memory

Project memory for coding agents that survives between sessions without turning into a
junk drawer. Two skills, two cadences:

- **`wrap`** runs at the end of every session. It stamps the focus file, updates each
  workstream in three lines, writes a dated session log with the *why* behind decisions,
  and commits. Fast.
- **`consolidate`** runs when a workstream closes. It reads the Why and Learnings
  sections of recent logs, moves durable facts into `MEMORY.md` or topic files, fixes
  facts the work made stale, archives old logs, and tags the run. Thorough.

## Why two cadences

Doing everything every session is slow and mostly wasted: routing facts into long-term
memory only matters when work closes. Doing nothing means the agent forgets. Splitting
the two keeps every session cheap while guaranteeing nothing reaches the archive
without its findings being promoted first.

## Memory layout

```
memory/
  CURRENT-FOCUS.md          volatile: live state, max 3 lines per workstream
  MEMORY.md                 durable routing layer: short facts and pointers
  <topic files>.md          durable detail and rationale
  logs/sessions/YYYY-MM-DD-<topic>.md   episodic: what happened and why
  logs/sessions/archive/    old logs, still searchable
  archive/memory-changelog.md
```

## Setup

1. Install the plugin:
   ```
   /plugin marketplace add mariofmachado/session-memory
   /plugin install session-memory@session-memory
   ```
2. Run `/session-memory:wrap` once. It offers to create `.session-memory.json` and the
   starter files.
3. Point your `CLAUDE.md` (or `AGENTS.md`) at it so every session starts by reading
   `memory/CURRENT-FOCUS.md` and `memory/MEMORY.md`.

The project must be a git repo: the consolidation marker is a git tag and logs are
archived with `git mv`.

## Config (`.session-memory.json`)

| Key | Default | What it does |
|---|---|---|
| `memory_dir` | `memory` | Where the memory files live |
| `repos` | `[{"path": ".", "push": false}]` | Repos wrap commits (and pushes) |
| `sprint_file` | `null` | Optional sprint board to keep tidy |
| `log_ttl_days` | `14` | Age at which logs become archive candidates |
| `nudge_floor` / `nudge_max` | `4` / `8` | When wrap mentions, then asks about, consolidation |
| `memory_line_word_flag` | `200` | Warn on MEMORY.md lines longer than this |
| `sprint_flag` / `sprint_cap` | `160` / `180` | Sprint file length warning / target |

## Contributing

Issues and pull requests welcome. Keep changes focused on one skill per PR and run the
skill's evals (`evals.json`) by hand before submitting.

## License

MIT
