#!/usr/bin/env bash
# Scaffold a tribunal project folder.
# Usage: new-tribunal.sh <dir> <prefix> "<title>" "<user name>"
#   prefix: short name prefix for the workers, e.g. db -> db-claude, db-codex, db-agy.
#           Must not clash with another tribunal's workers (on Herdr, names in `herdr agent list`).
# Leaves __QUESTION__, __PURPOSE_AND_LIMITS__, __LENS_*__, __PANES__
# placeholders for the orchestrator to fill in by hand (grep -rn '__[A-Z_]*__' <dir>).
# Stops before creating anything if neither Rex nor Herdr is installed.
set -euo pipefail
[ $# -ge 3 ] || { echo "usage: new-tribunal.sh <dir> <prefix> \"<title>\" [\"<user name>\"]" >&2; exit 1; }
dir="$1"; prefix="$2"; title="$3"; user="${4:-the user}"
here="$(cd "$(dirname "$0")/.." && pwd)"
[ -e "$dir" ] && [ -n "$(ls -A "$dir" 2>/dev/null)" ] && { echo "refusing: $dir exists and is not empty" >&2; exit 1; }
# Tool check: 1 means no multiplexer (stop), 2 means an agent CLI is missing (warn and go on).
tools=0; "$here/template/agents.sh" check || tools=$?
if [ "$tools" -eq 1 ]; then echo "not scaffolding $dir: install Rex or Herdr first" >&2; exit 1; fi
if [ "$tools" -ne 0 ]; then echo "warning: scaffolding anyway, but the missing tools above are needed before the workers can start" >&2; fi
mkdir -p "$dir"
cp -R "$here/template/." "$dir/"
cd "$dir"
grep -rlI '__\(PREFIX\|TITLE\|USER\)__' . | while read -r f; do
  P="$prefix" T="$title" U="$user" perl -pi -e 's/__PREFIX__/$ENV{P}/g; s/__TITLE__/$ENV{T}/g; s/__USER__/$ENV{U}/g' "$f"
done
mkdir -p rounds/r1-independent rounds/r2-critique rounds/r3-synthesis
: > input.txt
echo "scaffolded $dir"
echo "placeholders left to fill:"; grep -rnoI '__[A-Z_]*__' . | sort -u || true
