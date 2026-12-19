# session-memory

Project memory for coding agents that survives between sessions without turning into a
junk drawer. Two skills, two cadences:

- **`wrap`** runs at the end of every session. It stamps the focus file, updates each
  workstream in three lines, writes a dated session log with the *why* behind decisions,
  and commits. Fast.
- **`consolidate`** runs when a workstream closes. It reads the Why and Learnings
  sections of recent logs, moves durable facts into `MEMORY.md` or topic files, fixes
  facts the work made stale, archives old logs, and tags the run. Thorough.

## Status: shared as is

I built this for my own projects and made it public in case it's useful to someone. I
don't plan to add features.

If you want memory for Claude Code, start with one of these. Both are more complete:

- [Claude Code's auto memory](https://code.claude.com/docs/en/memory) is built in and on
  by default. Claude takes its own notes and reads them back in later sessions. If you
  run work in the cloud, [Projects](https://code.claude.com/docs/en/projects) (in beta)
  have a shared memory too.
- [claude-mem](https://github.com/thedotmack/claude-mem) records your sessions
  automatically and makes them searchable. It works with many other agents.

This plugin may still suit you if you want plain markdown files in your own repo, with
the reasons behind each decision written down. You have to remember to run it, though.
In my own use, I often didn't.

## Requirements

- [Claude Code](https://code.claude.com/docs)
- `git`, and a project that is a git repo: the consolidation marker is a git tag and logs
  are archived with `git mv`
- A Unix-like shell (macOS or Linux) with `bash`, `awk` and `grep`

Nothing else to install, and no other plugins needed.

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

Forks are welcome, and so are bug fixes. Keep changes focused on one skill per PR and run
the skill's evals (`evals.json`) by hand before submitting.

## License

MIT
