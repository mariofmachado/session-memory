# Why wrap works this way

## Two cadences, not one

An earlier design did everything every session: capture, route facts into long-term
memory, and archive old logs. Routing and archiving only matter when a workstream
closes, yet they ran every session. Shrinking the instructions didn't help; the
*workload* was on the hot path. The fix was cadence:

- **wrap** (every session): stamp, reconcile, log, commit. Cheap.
- **consolidate** (when a workstream closes): route, reconcile durable memory, archive.

## The staleness stamp

`last-updated` moves every wrap, even when nothing else changes, so a cold start can
compare it with the newest session log and tell whether the focus map is current.

## Tier purity

`CURRENT-FOCUS.md` holds only volatile state. If a line's truth doesn't change session
to session, it belongs in MEMORY.md or a topic file. A closed workstream is demoted to
`## Pending consolidation` rather than deleted, because wrap doesn't route: deleting it
would strand its findings in a log that will be archived, with nothing flagging them.

## The backlog gate

The dominant failure in agent memory systems is the agent skipping its own
consolidation. A pure suggestion decays; a hard block traps solo users. The middle path:
silent below a floor, a quiet count above it, a direct question past a maximum.

## The marker

"Since last consolidation" is a git tag, `consolidated-YYYY-MM-DD`, written by
consolidate. A tag adds no tracked file and keeps the cadence marker out of the volatile
tier.

## External grounding

- Separating volatile from durable memory is the common pattern (Cline's memory bank
  keeps `activeContext.md` apart from its durable files).
- Periodic consolidation is the norm; consolidating every session is the outlier.
- Fewer write points with harder gates beat many soft ones.
- Stale durable memory misleads a cold start, so reads carry an age signal.
