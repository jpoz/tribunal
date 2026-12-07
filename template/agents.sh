#!/usr/bin/env bash
# Start, prompt and check the tribunal's worker agents, through Rex or Herdr.
#
# Usage:
#   ./agents.sh check                                  confirm the tools are installed
#   ./agents.sh start [claude|codex|agy ...]           start workers (default: all three)
#   ./agents.sh prompt <claude|codex|agy|all> "<text>" type a prompt and submit it
#   ./agents.sh list                                   each worker, its state, and where it runs
#   ./agents.sh read <claude|codex|agy> [lines]        the last lines of a worker's screen (default 40)
#   ./agents.sh key <claude|codex|agy> <key>           press one key, for example escape or enter
#
# Multiplexer: Rex (https://www.superlogical.com/rex) or Herdr (https://herdr.dev).
#   Set TRIBUNAL_MUX=rex or TRIBUNAL_MUX=herdr to choose. Otherwise the script uses the one
#   the workers were started in, then the one this terminal is running in, then the only one
#   installed. It stops with an error if neither is installed.
#
#   Rex:   run this from a terminal inside Rex. The workers open side by side in a new tab
#          of that session. Set TRIBUNAL_REX_SESSION to use another session.
#   Herdr: give each worker a pane that is at a shell prompt in this folder:
#          CLAUDE_PANE=wX:p2 CODEX_PANE=wX:p3 AGY_PANE=wX:p4 ./agents.sh start
#          Find pane ids with: herdr pane list
#
# Exit status of `check`: 0 all tools found, 1 no multiplexer, 2 an agent or python3 is missing.
#
# WARNING: `start` uses flags that let the agents run any command without asking.
# Codex also runs without its sandbox. Only use it in this folder.

set -euo pipefail
cd "$(dirname "$0")"
PREFIX="${PREFIX:-__PREFIX__}"
STATE=".tribunal"
AGENTS="claude codex agy"
MUX=""

die() { echo "error: $*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

usage() { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; }

is_agent() { case " $AGENTS " in *" $1 "*) return 0 ;; *) return 1 ;; esac; }

need_agent() { is_agent "${1:-}" || die "unknown agent '${1:-}'. Use one of: $AGENTS"; }

# Decide which multiplexer to use, and stop if it is not installed.
pick_mux() {
  local m="${TRIBUNAL_MUX:-}"
  if [ -z "$m" ] && [ -f "$STATE/mux" ]; then m="$(cat "$STATE/mux")"; fi
  if [ -z "$m" ]; then
    if [ -n "${REX_SESSION:-}" ] && have rex; then m=rex
    elif [ "${HERDR_ENV:-}" = 1 ] && have herdr; then m=herdr
    elif have rex && have herdr; then
      die "Rex and Herdr are both installed, and this terminal is not running in either.
       Run this from a terminal inside one of them, or set TRIBUNAL_MUX=rex or TRIBUNAL_MUX=herdr."
    elif have rex; then m=rex
    elif have herdr; then m=herdr
    else
      die "neither Rex nor Herdr is installed (no 'rex' or 'herdr' command on PATH).
       A tribunal needs one of them to run its three worker agents side by side.
       Install Rex (https://www.superlogical.com/rex) or Herdr (https://herdr.dev), then try again."
    fi
  fi
  case "$m" in
    rex|herdr) ;;
    *) die "TRIBUNAL_MUX must be 'rex' or 'herdr', not '$m'." ;;
  esac
  if ! have "$m"; then
    local other=herdr url=https://www.superlogical.com/rex
    if [ "$m" = herdr ]; then other=rex; url=https://herdr.dev; fi
    if have "$other"; then
      die "this tribunal is set to use $m, but the '$m' command is not installed (not on PATH).
       Install it ($url), or switch to $other: TRIBUNAL_MUX=$other ./agents.sh start"
    fi
    die "the '$m' command is not installed (not on PATH). Install it ($url), then try again."
  fi
  MUX="$m"
}

# Read a value out of JSON on stdin: json_get key [key|index ...]
json_get() {
  python3 -c '
import json, sys
d = json.load(sys.stdin)
for k in sys.argv[1:]:
    d = d[int(k)] if isinstance(d, list) else d[k]
print("" if d is None else d)' "$@"
}

# ---------------------------------------------------------------- Rex

# Each started worker has a file .tribunal/<agent> holding "<session id> <block id>".
rex_session_of() { [ -f "$STATE/$1" ] && cut -d' ' -f1 "$STATE/$1"; }
rex_block_of()   { [ -f "$STATE/$1" ] && cut -d' ' -f2 "$STATE/$1"; }

# True while the worker's pane exists and its program has not exited.
rex_alive() {
  local s b out
  s="$(rex_session_of "$1")" || return 1
  b="$(rex_block_of "$1")" || return 1
  out="$(rex block call -s "$s" -b "$b" process 2>/dev/null)" || return 1
  [ -z "$(printf '%s' "$out" | json_get last_exit 2>/dev/null)" ]
}

rex_need() {
  rex_alive "$1" && return 0
  if [ -f "$STATE/$1" ]; then
    die "$PREFIX-$1 is no longer running (its pane closed or its program exited). Start it again: ./agents.sh start $1"
  fi
  die "$PREFIX-$1 has not been started. Run: ./agents.sh start $1"
}

rex_start() {
  local agent="$1"; shift
  local name="$PREFIX-$agent" s out block a anchor="" live=0 ratio=50
  if rex_alive "$agent"; then
    echo "  $name already running ($(rex_block_of "$agent"))"; return 0
  fi
  s="${TRIBUNAL_REX_SESSION:-${REX_SESSION:-}}"
  [ -n "$s" ] || die "no Rex session to start the workers in.
       Run this from a terminal inside Rex, or set TRIBUNAL_REX_SESSION to a session id from 'rex ls'."
  # Put the new pane beside a worker that is already running in this session, if there is one.
  for a in $AGENTS; do
    if [ "$a" != "$agent" ] && rex_alive "$a" && [ "$(rex_session_of "$a")" = "$s" ]; then
      anchor="$(rex_block_of "$a")"; live=$((live + 1))
    fi
  done
  echo "starting $name in Rex"
  if [ -n "$anchor" ]; then
    if [ "$live" -eq 1 ]; then ratio=67; fi   # 33/67 first, then 33/33/33
    out="$(rex split -s "$s" -b "$anchor" --split=right --ratio "$ratio" -c "$PWD" \
             --label "$name" --focus=false --json -- "$@")" ||
      { echo "  $name FAILED to start" >&2; return 1; }
  else
    out="$(rex run -s "$s" -c "$PWD" --label "$name" --focus=false --json -- "$@")" ||
      { echo "  $name FAILED to start" >&2; return 1; }
    rex window rename -s "$s" "$(printf '%s' "$out" | json_get window_id)" "$PREFIX tribunal" >/dev/null 2>&1 || true
  fi
  block="$(printf '%s' "$out" | json_get block_ids 0)"
  printf '%s %s\n' "$s" "$block" > "$STATE/$agent"
  echo "  $name started ($block)"
}

rex_prompt() {
  local agent="$1" text="$2" s b
  rex_need "$agent"
  s="$(rex_session_of "$agent")"; b="$(rex_block_of "$agent")"
  printf '%s' "$text" | rex send -s "$s" -b "$b"
  # Give the agent's input box a moment, so Enter submits the text and is not taken as part of a paste.
  sleep "${TRIBUNAL_SUBMIT_DELAY:-1}"
  rex send-key -s "$s" -b "$b" enter
  echo "prompted $PREFIX-$agent"
}

rex_state() {
  local agent="$1" s b out state
  if [ ! -f "$STATE/$agent" ]; then echo "not started"; return 0; fi
  if ! rex_alive "$agent"; then echo "exited (pane closed or program ended)"; return 0; fi
  s="$(rex_session_of "$agent")"; b="$(rex_block_of "$agent")"
  out="$(rex block call -s "$s" -b "$b" program_status 2>/dev/null)" || out=""
  state="$(printf '%s' "$out" | python3 -c '
import json, sys
try: r = json.load(sys.stdin).get("records") or []
except Exception: r = []
print(r[0].get("state", "") if r else "")' 2>/dev/null)" || state=""
  # Not every agent reports a status to Rex. For those, look at the screen with `read`.
  echo "${state:-running (no status reported)}"
}

rex_list() {
  local a
  for a in $AGENTS; do
    printf '%-14s %-34s %s\n' "$PREFIX-$a" "$(rex_state "$a")" "$(rex_block_of "$a" || true)"
  done
}

rex_read() {
  rex_need "$1"
  # Agents pad their screens with blank lines, so drop those before taking the tail.
  rex capture -s "$(rex_session_of "$1")" -b "$(rex_block_of "$1")" --trim |
    { grep -v '^[[:space:]]*$' || true; } | tail -n "$2"
}

rex_key() {
  local key="$2"
  if [ "$key" = esc ]; then key=escape; fi
  rex_need "$1"
  rex send-key -s "$(rex_session_of "$1")" -b "$(rex_block_of "$1")" "$key"
}

# -------------------------------------------------------------- Herdr

herdr_start() {
  local agent="$1"; shift 2   # drop the agent and its program name: herdr starts it by kind
  local name="$PREFIX-$agent" pane=""
  case "$agent" in
    claude) pane="${CLAUDE_PANE:-}" ;;
    codex)  pane="${CODEX_PANE:-}" ;;
    agy)    pane="${AGY_PANE:-}" ;;
  esac
  if [ -z "$pane" ]; then
    echo "  $name skipped: set its *_PANE env var (see herdr pane list)" >&2; return 1
  fi
  echo "starting $name in Herdr pane $pane"
  if herdr agent start "$name" --kind "$agent" --pane "$pane" --timeout 60000 -- "$@" >/dev/null; then
    echo "  $name ready"
  else
    echo "  $name FAILED (is $pane at a shell prompt?)" >&2; return 1
  fi
}

herdr_prompt() { herdr agent prompt "$PREFIX-$1" "$2"; echo "prompted $PREFIX-$1"; }

herdr_list() {
  herdr agent list | grep -F -e "$PREFIX-" || echo "no agents named $PREFIX-* in Herdr"
}

herdr_read() { herdr agent read "$PREFIX-$1" --lines "$2"; }

herdr_key() {
  local key="$2"
  if [ "$key" = escape ]; then key=esc; fi
  herdr agent send-keys "$PREFIX-$1" "$key"
}

# ----------------------------------------------------------- commands

cmd_check() {
  local a missing=0
  pick_mux
  echo "multiplexer: $MUX ($(command -v "$MUX"))"
  if ! have python3; then
    echo "missing: python3 (needed by this script)" >&2; missing=2
  fi
  for a in $AGENTS; do
    if have "$a"; then
      echo "agent: $a ($(command -v "$a"))"
    else
      echo "missing: the '$a' command. That worker cannot start until it is installed." >&2; missing=2
    fi
  done
  return "$missing"
}

cmd_start() {
  local t failed=0
  local targets=("$@")
  if [ ${#targets[@]} -eq 0 ]; then targets=($AGENTS); fi
  for t in "${targets[@]}"; do need_agent "$t"; done
  pick_mux
  mkdir -p "$STATE"
  if [ -f "$STATE/mux" ] && [ "$(cat "$STATE/mux")" != "$MUX" ]; then
    echo "switching this tribunal from $(cat "$STATE/mux") to $MUX. Workers started in the old one are left running."
    rm -f "$STATE/claude" "$STATE/codex" "$STATE/agy"
  fi
  printf '%s\n' "$MUX" > "$STATE/mux"
  for t in "${targets[@]}"; do
    if ! have "$t"; then
      echo "  $PREFIX-$t skipped: the '$t' command is not installed (not on PATH)" >&2; failed=1; continue
    fi
    case "$t" in
      claude) "${MUX}_start" claude claude --dangerously-skip-permissions --effort max || failed=1 ;;
      codex)  "${MUX}_start" codex codex --dangerously-bypass-approvals-and-sandbox --search \
                -c 'model_reasoning_effort="xhigh"' || failed=1 ;;
      agy)    "${MUX}_start" agy agy --dangerously-skip-permissions --effort high || failed=1 ;;
    esac
  done
  if [ "$MUX" = rex ]; then
    echo "before prompting, check each worker is at its input box: ./agents.sh read <agent>"
  fi
  return "$failed"
}

cmd_prompt() {
  local who="${1:-}" text="${2:-}" a
  [ -n "$text" ] || die "usage: ./agents.sh prompt <claude|codex|agy|all> \"<text>\""
  text="$(printf '%s' "$text" | tr '\n' ' ')"   # a newline would submit the prompt early
  pick_mux
  if [ "$who" = all ]; then
    for a in $AGENTS; do "${MUX}_prompt" "$a" "$text"; done
  else
    need_agent "$who"; "${MUX}_prompt" "$who" "$text"
  fi
}

cmd="${1:-}"
if [ $# -gt 0 ]; then shift; fi
case "$cmd" in
  check)  cmd_check ;;
  start)  cmd_start "$@" ;;
  prompt) cmd_prompt "$@" ;;
  list)   pick_mux; "${MUX}_list" ;;
  read)   need_agent "${1:-}"; pick_mux; "${MUX}_read" "$1" "${2:-40}" ;;
  key)    need_agent "${1:-}"; [ -n "${2:-}" ] || die "usage: ./agents.sh key <agent> <key>"
          pick_mux; "${MUX}_key" "$1" "$2" ;;
  ""|-h|--help|help) usage ;;
  *) usage >&2; die "unknown command '$cmd'" ;;
esac
