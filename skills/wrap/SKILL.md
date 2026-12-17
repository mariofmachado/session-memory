---
name: wrap
description: 'Ends a working session by capturing what happened before context is lost: stamps the focus file, reconciles active workstreams, writes a dated session log with the WHY behind decisions, and commits. Use when the user says "wrap", "wrap up", "end of session", "save where we are", "handoff", or is about to close the session. Fast and mechanical; it never routes facts into long-term memory or archives logs (that is the consolidate skill).'
license: MIT
metadata:
  pairs-with: consolidate
---

# wrap

End-of-session standup. Runs every session. Captures the volatile state and the
narrative, then commits. It does **no** routing into durable memory and **no** archiving.
Those belong to `consolidate`, which runs when a workstream closes.

## Memory tiers this skill writes

| Tier | File | Holds | Written by |
|---|---|---|---|
| Volatile | `CURRENT-FOCUS.md` | live state of each workstream | wrap |
| Episodic | `logs/sessions/YYYY-MM-DD-<topic>.md` | what happened and WHY | wrap |
| Durable | `MEMORY.md` + topic files | facts and decisions that outlive a workstream | consolidate |

## Step 0: Load config

Read `.session-memory.json` at the project root. Missing keys take the defaults in
[assets/session-memory.json](assets/session-memory.json). Config paths (`memory_dir`,
`sprint_file`, `repos[].path`) are relative to the project root or absolute. Memory
files named below (`CURRENT-FOCUS.md`, `MEMORY.md`, `logs/...`) are relative to
`memory_dir`.

If the project's `CLAUDE.md` or `AGENTS.md` defines extra memory rules (a multi-file
sprint board, per-section line budgets, index conventions), follow them too. They
extend this skill; they don't replace its steps.

**First run** (no config, or `memory_dir` has no `CURRENT-FOCUS.md`): offer to create the
config and copy [assets/CURRENT-FOCUS.md](assets/CURRENT-FOCUS.md) and
[assets/MEMORY.md](assets/MEMORY.md) into `memory_dir`. Ask once; do not create files
without a yes.

## Step 1: Stamp, sprint, and warnings

- In `CURRENT-FOCUS.md`, set `<!-- last-updated: YYYY-MM-DD -->` to today. A bare date,
  nothing else. Move it every wrap, even if nothing else changed: it is the cold-start
  staleness signal.
- **Sprint file (only if `sprint_file` is set).** Move tasks worked this session to the
  right section. Print `wc -l <sprint_file>`. Over `sprint_flag` lines: add
  `Sprint file: N lines, over <sprint_flag>; run consolidate to compress` to the summary.
  **Never compress it here.**
- **MEMORY line-length warning.** Line counts miss a fact that keeps getting appended to
  one line. Print any content line over `memory_line_word_flag` words:
  ```bash
  awk '!/^[[:space:]]*<!--/ && NF>200 {printf "  MEMORY.md line %d: %d words\n", NR, NF}' MEMORY.md
  ```
  (Substitute the configured threshold for 200.) For each hit, add
  `MEMORY.md: line N over <flag> words; route or confirm at consolidate` to the summary.
  It is a smoke alarm, not an order to split. **Never edit MEMORY.md here.**

## Step 2: Reconcile active workstreams (3-line cap)

In `CURRENT-FOCUS.md`, each workstream gets at most three lines: **state / gated on /
next action.** Add new ones, update live ones, move dormant ones to `## Backlog`.
Findings become pointers, never prose.

**Closed workstream: demote, don't delete.** Move it under `## Pending consolidation` as
one line (`<name>: closed YYYY-MM-DD, findings not yet graduated`) and suggest running
`consolidate`. Deleting it would leave its findings only in a session log that will
eventually be archived, with nothing flagging that they never reached durable memory.

## Step 3: Session log

Create `logs/sessions/YYYY-MM-DD-<topic>.md` (topic = 2-4 word slug). Format:
[references/session-log-format.md](references/session-log-format.md).

- **WHY is mandatory, scaled to the session.** What was tried and abandoned, which
  alternatives were rejected. It is the most valuable and least reconstructable thing a
  wrap produces. A purely mechanical session may write one line ("no real decisions").
- `## Why` and `## Learnings` are load-bearing: `consolidate` sweeps those headings to
  find durable facts. Do not add a separate "candidates" list.

## Step 4: Commit (and push where configured)

For each entry in `repos` that this session touched:

1. `git -C <path> status --short`
2. Stage the paths this session touched, explicitly. Never `git add --all`, never tool
   caches.
3. `git -C <path> commit -m "wrap: YYYY-MM-DD <summary>"`
4. If `push: true`, `git -C <path> push`.

One git command per call. Skip repos with no changes. Record each hash and push result.

## Step 5: Summary and backlog guard

Find the last consolidation marker and count session logs newer than it:

```bash
git tag --list 'consolidated-*' --sort=-refname | head -1
```

N = session logs whose filename date is after the tag's date (all logs if no tag).

```
wrap complete: YYYY-MM-DD

Sprint:         [updated | no changes | not configured]
CURRENT-FOCUS:  stamped YYYY-MM-DD; [workstreams touched]; [closed -> pending consolidation]
Session log:    logs/sessions/<file>
Git:            [per repo: hash + push result | no changes]
[Unconsolidated logs: N]
[warnings from Step 1]
```

**Backlog gate (three tiers):**
- N < `nudge_floor`: omit the line. A count you can't act on is noise.
- `nudge_floor` <= N < `nudge_max`: print `Unconsolidated logs: N`.
- N >= `nudge_max`: print `Consolidation overdue (N logs)` and ask the user directly
  whether to run `consolidate` now. Never block the wrap on it.

## Why it works this way

Read [references/why.md](references/why.md) only when a step is ambiguous.
