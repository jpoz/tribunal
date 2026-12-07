#!/usr/bin/env bash
# Install the tribunal skill for Claude Code, Codex and Antigravity.
#
# Usage:
#   ./install.sh                  install for every one of the three found on this machine
#   ./install.sh codex agy        install only for the agents named (claude, codex, agy)
#   ./install.sh --remove         remove the links this script made (also takes agent names)
#   ./install.sh --dry-run        show what would happen and change nothing
#
# It links this folder into each agent's skills folder, so `git pull` here updates all of
# them. A skill named tribunal that this script did not link is left alone and reported.
#
# Where each agent looks for skills:
#   claude   ~/.claude/skills/            (or $CLAUDE_CONFIG_DIR/skills/)
#   codex    ~/.codex/skills/             (or $CODEX_HOME/skills/)
#   agy      ~/.gemini/config/skills/

set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd -P)"
name=tribunal
remove=0; dry=0; picked=""; status=0

usage() { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; }

for arg in "$@"; do
  case "$arg" in
    --remove) remove=1 ;;
    --dry-run) dry=1 ;;
    -h|--help) usage; exit 0 ;;
    claude|codex|agy) picked="$picked $arg" ;;
    *) usage >&2; echo "error: unknown argument '$arg'" >&2; exit 1 ;;
  esac
done

# The agent's config folder, and the command that shows it is installed.
home_of() {
  case "$1" in
    claude) echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" ;;
    codex)  echo "${CODEX_HOME:-$HOME/.codex}" ;;
    agy)    echo "$HOME/.gemini" ;;
  esac
}
skills_dir_of() {
  case "$1" in
    agy) echo "$(home_of agy)/config/skills" ;;
    *)   echo "$(home_of "$1")/skills" ;;
  esac
}
label_of() {
  case "$1" in claude) echo "Claude Code" ;; codex) echo "Codex" ;; agy) echo "Antigravity" ;; esac
}
found() { command -v "$1" >/dev/null 2>&1 || [ -d "$(home_of "$1")" ]; }

# True if the path is, or links to, this folder.
is_here() { [ -d "$1" ] && [ "$(cd "$1" 2>/dev/null && pwd -P)" = "$here" ]; }

run() { if [ "$dry" -eq 1 ]; then echo "  would run: $*"; else "$@"; fi; }

install_one() {
  local agent="$1" dir target
  dir="$(skills_dir_of "$agent")"; target="$dir/$name"
  if is_here "$target"; then
    echo "$(label_of "$agent"): already installed ($target)"
  elif [ -e "$target" ] || [ -L "$target" ]; then
    echo "$(label_of "$agent"): $target already exists and is not this folder. Left alone." >&2
    status=1
  else
    run mkdir -p "$dir"
    run ln -s "$here" "$target"
    echo "$(label_of "$agent"): installed ($target -> $here)"
  fi
}

remove_one() {
  local agent="$1" target
  target="$(skills_dir_of "$agent")/$name"
  if [ -L "$target" ] && is_here "$target"; then
    run rm "$target"
    echo "$(label_of "$agent"): removed $target"
  elif is_here "$target"; then
    echo "$(label_of "$agent"): $target is this folder itself, not a link. Delete the folder to remove it."
  elif [ -e "$target" ] || [ -L "$target" ]; then
    echo "$(label_of "$agent"): $target was not made by this script. Left alone." >&2
  else
    echo "$(label_of "$agent"): not installed"
  fi
}

any=0
for agent in claude codex agy; do
  if [ -n "$picked" ]; then
    case " $picked " in *" $agent "*) ;; *) continue ;; esac
  elif ! found "$agent"; then
    echo "$(label_of "$agent"): not found on this machine, skipped"
    continue
  fi
  any=1
  if [ "$remove" -eq 1 ]; then remove_one "$agent"; else install_one "$agent"; fi
done

if [ "$any" -eq 0 ]; then
  echo "error: none of Claude Code, Codex or Antigravity was found. Install one, or name it: ./install.sh claude" >&2
  exit 1
fi
if [ "$remove" -eq 0 ] && [ "$dry" -eq 0 ]; then
  echo "Start a new session in each agent to pick up the skill."
fi
exit "$status"
