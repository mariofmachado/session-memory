# Why consolidate works this way

## Consolidation is the only path to durable memory

Session logs are episodic and eventually archived. Consolidate is the one step that
moves what they learned into MEMORY.md and topic files. It produces no error when
skipped, which is why the summary carries a trip-wire.

## RECONCILE exists because PROMOTE only adds

A fact already in MEMORY that the closing workstream made stale lives in no recent log,
so a sweep of logs never surfaces it. Reading the touched MEMORY sections at the top of
Step 2 costs nothing extra (Step 3 edits them anyway) and catches it. Scope is the
touched sections only; a stale fact elsewhere can slip through. If that ever bites, widen
the read.

## Indexes before MEMORY

Updating per-folder indexes first means MEMORY never points at a file its index doesn't
list yet.

## Archiving is coupled to consolidation

Logs are archived only here, never by wrap and never on a timer. So a log can't leave
the live folder before the consolidation that graduates it. The 3-line cap on
CURRENT-FOCUS is safe because of this coupling.

## Archive, not delete

The window keeps the live folder small so recency sorts and searches stay cheap. That
doesn't need deletion. `git mv` keeps everything searchable in `archive/`.

## The scan is a script, not a promise

An earlier version had the agent assert it had checked each log for unpromoted
rationale. A rushed agent can emit the assertion without doing the work. A grep can't be
faked, so the script prints WHY-CLEAN or WHY-FLAG per log and only flagged logs need a
human read. The heading pattern targets rationale headings only; matching structural
headings like "Open threads" flagged every log and taught reviewers to ignore flags.

## The marker

A `consolidated-YYYY-MM-DD` git tag, written after the commit. A tag on an uncommitted
tree would claim a completeness the tree doesn't have.
