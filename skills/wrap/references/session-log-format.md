# Session log format

Path: `logs/sessions/YYYY-MM-DD-<topic>.md`, topic a 2-4 word slug
(`checkout-redesign`, `login-bug-fix`).

```markdown
---
date: YYYY-MM-DD
type: session-log
topic: <slug>
---

# Session: <human-readable topic> (YYYY-MM-DD)

## What changed
- <file or system> · <what was done> · <outcome>

## Why
- <decision>: <alternatives considered and rejected, what was tried and abandoned>

## Learnings
- <reusable insight, gotcha, or pattern worth carrying forward>

## Open threads
- <anything unresolved, written so it can be picked up cold>

## Next
- <first concrete action next session>
```

**Length:** 10-30 lines. Dense and specific. A quiet session can be 5 lines, but always
write one.

**`## Why` and `## Learnings` are the durable-fact carrier.** `consolidate` reads these
headings across every log since the last consolidation. Don't skimp on them.

**Open threads must stand alone.** A future session should be able to act on each one
without asking what it means.
