---
name: consolidate
description: 'Graduates durable facts from recent session logs into long-term project memory when a workstream closes: sweeps Why/Learnings/Decisions headings, routes each fact to MEMORY.md or a topic file, corrects facts the work made stale, compresses the sprint file, archives expired logs, and tags the run. Use when the user says "consolidate", "close out this workstream", "clean up memory", or when wrap reports consolidation is overdue.'
license: MIT
metadata:
  pairs-with: wrap
---

# consolidate

Post-mortem consolidation. The expensive routing and archiving work that does not
belong on the per-session `wrap`. Run it when a workstream closes or `wrap` says it is
overdue.

## Step 0: Load config

Read `.session-memory.json` at the project root (same file and defaults as `wrap`:
`memory_dir`, `repos`, `sprint_file`, `log_ttl_days`, `memory_line_word_flag`,
`sprint_flag`, `sprint_cap`). Config paths are relative to the project root; memory
files named below are relative to `memory_dir`. Project rules in `CLAUDE.md` or
`AGENTS.md` (sprint layout, line budgets, index conventions) extend these steps.

Copy this checklist and tick it off:

```
- [ ] 1 Sweep
- [ ] 2 Route + reconcile
- [ ] 3 Indexes, then MEMORY.md
- [ ] 4 Sprint compaction (if configured)
- [ ] 5 Archive expired logs
- [ ] 6 Summary + trip-wire
- [ ] 7 Commit + tag
```

## Step 1: Sweep

```bash
git tag --list 'consolidated-*' --sort=-refname | head -1
```

Window = every log in `logs/sessions/` with a filename date after that tag (all logs on
the first run). Read the `## Why`, `## Learnings` and `## Decisions` sections of each.
Those headings already hold the durable facts; don't build a separate candidates list.

## Step 2: Route + reconcile (the load-bearing step)

First, read the MEMORY.md sections and topic files the closing workstream touches. That
one read serves both passes below.

**PROMOTE.** For every durable fact, decision, rule or named entity in the sweep, write a
routing line, then act on it in the same run:

```
PROMOTE <one-line fact> -> MEMORY | TOPIC:<path> | NONE
```

- **MEMORY:** a fact, decision or entity worth surfacing at the routing layer.
- **TOPIC:<path>:** rationale or domain detail; write it in that topic file.
- **NONE:** purely episodic; fine to lose when the log is archived.

MEMORY holds the *fact*; a topic file holds the *rationale*. A fact already in MEMORY
does not discharge a rationale owed to a topic file.

**RECONCILE.** Scan the sections you just read for facts this workstream contradicts or
supersedes:

```
RECONCILE <stale fact> -> CORRECT:<new value> | DELETE | KEEP
```

PROMOTE only adds; RECONCILE catches a durable fact that just went stale, which no
session log would surface.

If you catch yourself marking everything NONE to move fast, stop. That is the failure
this step exists to prevent.

**Clear `## Pending consolidation`** in `CURRENT-FOCUS.md`: route each parked
workstream's findings, delete its line, and drop the heading once empty.

## Step 3: Indexes, then MEMORY.md

- If the project keeps per-folder `_index.md` files, update them **before** MEMORY.md,
  so MEMORY never points at a file its index doesn't list.
- Apply the PROMOTE and RECONCILE edits to MEMORY.md.
- **Changelog cap:** keep about 3 changelog comments at the top of MEMORY.md; move older
  ones to `archive/memory-changelog.md`, newest first.
- **Clear every line-length flag `wrap` carried.** Re-run:
  ```bash
  awk '!/^[[:space:]]*<!--/ && NF>200 {printf "  line %d: %d words\n", NR, NF}' MEMORY.md
  ```
  For each hit, either **route** it (it bundles current state, history and caveats: move
  history and caveats to a topic file, keep current state plus a pointer) or **keep and
  record** it ("line N reviewed, coherent, kept"). Never skip one silently.

## Step 4: Sprint compaction (only if `sprint_file` is set)

`wc -l <sprint_file>`. At or under `sprint_flag`: skip. Over it:

1. Collapse each Done item's notes to one line: status, date, session-log pointer.
   Confirm the log exists first; if it doesn't, keep the note in full in the archive.
2. Move closed Done weeks to `archive/YYYY-WW.md` with their notes intact.
3. Trim any running changelog in the file's header or footer to the newest ~3 entries.

Done means duplicated prose is gone and the file is under `sprint_cap`. Never compress
live Active notes to chase the number. Still over the cap after that: tell the user.

## Step 5: Archive expired logs (only here, never in wrap)

```bash
bash "${CLAUDE_PLUGIN_ROOT}/skills/consolidate/scripts/archive-candidates.sh" <memory_dir> <log_ttl_days>
```

The script moves nothing. For each `ARCHIVE` candidate:

- **WHY-CLEAN:** move it.
- **WHY-FLAG:** stop. Open the log and confirm the flagged sections graduated in Step 2.
  Promote anything that didn't, then move it. This check covers logs outside the Step 1
  window too.

```bash
git mv "logs/sessions/<file>.md" "logs/sessions/archive/"
```

Archive, never delete: the content stays searchable. Archiving changes the path, so
links to the old path break; the script only protects logs named in CURRENT-FOCUS.
More than 10 candidates: say so loudly in the summary (it usually means a skipped
consolidation).

## Step 6: Summary + trip-wire

```
consolidate complete: YYYY-MM-DD

Window:         N logs since consolidated-YYYY-MM-DD | first run, all logs
Consolidation:  X -> MEMORY, Y -> topic, Z -> none
MEMORY.md:      N lines; sections touched; K changelog entries archived
Sprint file:    N -> M lines | skipped | not configured
Archived logs:  N (filenames + WHY-CLEAN/WHY-FLAG) | none expired
Marker:         consolidated-YYYY-MM-DD
```

**Trip-wire:** if Consolidation reads `0 -> MEMORY, 0 -> topic`, write
`nothing durable, confirmed` instead. An unconfirmed all-zero line means Step 2 was
skipped.

## Step 7: Commit + tag (this skill owns its commit)

Do not leave a dirty tree for the next wrap. One git command per call:

```bash
git add -- <MEMORY.md> <CURRENT-FOCUS.md> <logs/sessions/> <other touched paths>
git status --short
git commit -m "consolidate: YYYY-MM-DD <summary>"
git tag -f "consolidated-YYYY-MM-DD"
```

Explicit pathspecs only. Tag after the commit, never before. Done means a clean tree for
the touched files, a commit, and a tag pointing at it.

## Why it works this way

Read [references/why.md](references/why.md) only when a step is ambiguous.
