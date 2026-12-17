#!/usr/bin/env bash
# Dry run: list session logs old enough to archive. Moves NOTHING.
#
# Usage: archive-candidates.sh <memory_dir> [ttl_days]
#   memory_dir  folder holding CURRENT-FOCUS.md and logs/sessions/
#   ttl_days    default 14
#
# Output, one line per log:
#   ARCHIVE <file>          old enough, tracked, not referenced; followed by
#     WHY-CLEAN             no rationale heading found, safe to move
#     WHY-FLAG + headings   rationale headings present: confirm they graduated first
#   HOLD-REFERENCED <file>  still named in CURRENT-FOCUS.md
#   SKIP-UNTRACKED <file>   not committed to git (commit before archiving)
#   SKIP-NODATE <file>      filename has no YYYY-MM-DD prefix
set -euo pipefail

mem="${1:?usage: archive-candidates.sh <memory_dir> [ttl_days]}"
ttl="${2:-14}"
cd "$mem"

if ! cutoff=$(date -v-"${ttl}"d +%Y%m%d 2>/dev/null); then
  cutoff=$(date -d "${ttl} days ago" +%Y%m%d)
fi

shopt -s nullglob
count=0
for f in logs/sessions/*.md; do
  base=$(basename "$f")
  d=$(printf '%s' "$base" | grep -oE '^[0-9]{4}-[0-9]{2}-[0-9]{2}' || true)
  [ -z "$d" ] && { echo "SKIP-NODATE $f"; continue; }
  [ "${d//-/}" -ge "$cutoff" ] && continue
  if [ -f CURRENT-FOCUS.md ] && grep -qF "$base" CURRENT-FOCUS.md; then
    echo "HOLD-REFERENCED $f"; continue
  fi
  git ls-files --error-unmatch "$f" >/dev/null 2>&1 \
    || { echo "SKIP-UNTRACKED $f (commit before archiving)"; continue; }
  # Mechanical WHY-scan: rationale-bearing headings only. Structural headings like
  # "## Open threads" appear in nearly every log; flagging them trains reviewers to
  # wave flags through.
  headings=$(grep -niE '^#{1,3}[[:space:]]*(why|decision|rationale|learning|consolidation|discard|reject|alternativ)' "$f" || true)
  echo "ARCHIVE $f"
  if [ -n "$headings" ]; then
    echo "  WHY-FLAG (confirm these graduated before archiving):"
    printf '%s\n' "$headings" | sed 's/^/    /'
  else
    echo "  WHY-CLEAN"
  fi
  count=$((count + 1))
done
[ "$count" -eq 0 ] && echo "no logs past the ${ttl}-day window"
exit 0
