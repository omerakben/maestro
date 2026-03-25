#!/usr/bin/env bash
###############################################################################
#  MAESTRO — Autonomous Claude Code Orchestrator  v2
#  ====================================================
#  Generalized version: Works with any project
#
#  Runs a perpetual session-start → session-implement → session-end cycle
#  with clean Claude Code sessions, pause windows, and intervention gates.
#
#  v2 CHANGES (2026-03-25):
#    - Generalized from TUEL AI Blueprint orchestrator
#    - Configuration via environment variables at top
#    - Replaced fragile output-text-scanning with FILE-BASED signaling
#    - Claude creates .claude/orchestrator/NEEDS_INTERVENTION when stuck
#    - Added .claudeignore so Claude sessions never read orchestrator code
#    - Added health heartbeat file for external monitors
#
#  Usage:
#    ./orchestrator.sh              # Run in foreground (tmux recommended)
#    ./orchestrator.sh --dry-run    # Print what would happen, don't execute
#    ./orchestrator.sh --once       # Run exactly one cycle then exit
#
#  Intervention signals:
#    Claude creates NEEDS_INTERVENTION file → orchestrator pauses + notifies
#    You create PAUSE file                  → orchestrator waits for removal
#    You create STOP file                   → orchestrator shuts down
#
#  Prerequisites:
#    - Claude Code CLI (`claude`) on PATH
#    - Node.js 18+
#    - Max subscription recommended
#    - tmux for persistent sessions
###############################################################################

set -euo pipefail

# ─── Configuration ──────────────────────────────────────────────────────────
# These values should match your setup. Override via environment variables.
# Example: export MAESTRO_PROJECT_DIR="/path/to/project" && ./orchestrator.sh

# Project-specific settings (required)
PROJECT_DIR="${MAESTRO_PROJECT_DIR:-.}"
CLAUDE_DIR="${PROJECT_DIR}/.claude"
ORCH_DIR="${CLAUDE_DIR}/orchestrator"
LOG_DIR="${ORCH_DIR}/logs"

# State files
STATE_FILE="${ORCH_DIR}/state.json"
LOCK_FILE="${ORCH_DIR}/orchestrator.lock"
HEARTBEAT_FILE="${ORCH_DIR}/heartbeat"
INTERVENTION_FILE="${ORCH_DIR}/NEEDS_INTERVENTION"

# Notification recipient (iMessage email address)
IMESSAGE_TO="${MAESTRO_IMESSAGE_TO:-}"

# Project branding (for notifications)
PROJECT_NAME="${MAESTRO_PROJECT_NAME:-MAESTRO}"

# Timing (seconds)
PAUSE_AFTER_IMPLEMENT=300      # 5 min cool-down after session-implement
PAUSE_FOR_CODE_REVIEW=900      # 15 min wait for GitHub review agents
PAUSE_BETWEEN_FAILURES=600     # 10 min back-off on failure
MAX_IMPLEMENT_TIMEOUT=14400    # 4 hour hard ceiling for session-implement
MAX_CONSECUTIVE_FAILURES=3     # Stop after N consecutive failures
MAX_CYCLES=0                   # 0 = unlimited

# Claude Code flags — each phase runs as a fresh headless session
CLAUDE_CMD="claude"
CLAUDE_FLAGS="--dangerously-skip-permissions --model claude-opus-4-6"
OUTPUT_FORMAT="--output-format json"
MAX_TURNS_START="--max-turns 50"
MAX_TURNS_IMPLEMENT="--max-turns 80"
MAX_TURNS_END="--max-turns 50"

# ─── Colours & Logging ─────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

log()  { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] ${GREEN}[INFO]${NC}  $*" | tee -a "${LOG_DIR}/orchestrator.log"; }
warn() { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] ${YELLOW}[WARN]${NC}  $*" | tee -a "${LOG_DIR}/orchestrator.log"; }
err()  { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] ${RED}[ERROR]${NC} $*" | tee -a "${LOG_DIR}/orchestrator.log"; }
phase(){ echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}" | tee -a "${LOG_DIR}/orchestrator.log"
         echo -e "${BLUE}  ▶ $*${NC}" | tee -a "${LOG_DIR}/orchestrator.log"
         echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n" | tee -a "${LOG_DIR}/orchestrator.log"; }

# ─── Initialisation ─────────────────────────────────────────────────────────
DRY_RUN=false; RUN_ONCE=false
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --once)    RUN_ONCE=true ;;
  esac
done

mkdir -p "${LOG_DIR}"

# Validate required configuration
if [ ! -d "$PROJECT_DIR" ]; then
  err "PROJECT_DIR does not exist: $PROJECT_DIR"
  err "Set MAESTRO_PROJECT_DIR environment variable to your project path"
  exit 1
fi

# Single-instance guard
if [ -f "$LOCK_FILE" ]; then
  EXISTING_PID=$(cat "$LOCK_FILE" 2>/dev/null || echo "")
  if [ -n "$EXISTING_PID" ] && kill -0 "$EXISTING_PID" 2>/dev/null; then
    err "Orchestrator already running (PID ${EXISTING_PID}). Exiting."
    exit 1
  else
    warn "Stale lock file found. Removing."
    rm -f "$LOCK_FILE"
  fi
fi
echo $$ > "$LOCK_FILE"

# ─── Portable timeout ──────────────────────────────────────────────────────
if command -v timeout &>/dev/null; then
  TIMEOUT_CMD="timeout"
elif command -v gtimeout &>/dev/null; then
  TIMEOUT_CMD="gtimeout"
else
  TIMEOUT_CMD="__bash_timeout"
fi

__bash_timeout() {
  local duration="$1"; shift
  "$@" &
  local cmd_pid=$!
  (
    sleep "$duration"
    kill "$cmd_pid" 2>/dev/null && exit 124
  ) &
  local watcher_pid=$!
  wait "$cmd_pid" 2>/dev/null
  local exit_code=$?
  kill "$watcher_pid" 2>/dev/null
  wait "$watcher_pid" 2>/dev/null
  return $exit_code
}

# ─── State Management ──────────────────────────────────────────────────────
init_state() {
  if [ ! -f "$STATE_FILE" ]; then
    cat > "$STATE_FILE" <<EOF
{
  "cycle_count": 0,
  "consecutive_failures": 0,
  "last_phase": "idle",
  "last_session_id": null,
  "last_cycle_start": null,
  "last_error": null,
  "intervention_required": false,
  "intervention_reason": null
}
EOF
  fi
}

read_state()  { python3 -c "import json; d=json.load(open('${STATE_FILE}')); print(d.get('$1',''))" 2>/dev/null; }
write_state() {
  python3 -c "
import json, sys
with open('${STATE_FILE}','r') as f: d=json.load(f)
d['$1'] = $2
with open('${STATE_FILE}','w') as f: json.dump(d, f, indent=2)
" 2>/dev/null
}

# ─── Heartbeat (for external monitors) ─────────────────────────────────────
update_heartbeat() {
  echo "{\"pid\":$$,\"phase\":\"$1\",\"cycle\":$2,\"ts\":\"$(date -u '+%Y-%m-%dT%H:%M:%SZ')\"}" > "$HEARTBEAT_FILE"
}

# ─── Cleanup ────────────────────────────────────────────────────────────────
cleanup() {
  log "Shutting down orchestrator (PID $$)..."
  rm -f "$LOCK_FILE"
  rm -f "$HEARTBEAT_FILE"
  write_state "last_phase" '"shutdown"'
  exit 0
}
trap cleanup SIGINT SIGTERM EXIT

# ─── Notification: iMessage + macOS banner ──────────────────────────────────
notify() {
  local title="$1" body="$2"
  local full_msg="${PROJECT_NAME} Orchestrator — ${title}: ${body} ($(date '+%H:%M:%S'))"

  osascript -e "display notification \"${body}\" with title \"${PROJECT_NAME} Orchestrator\" subtitle \"${title}\"" 2>/dev/null || true

  # Only send iMessage if IMESSAGE_TO is configured
  if [ -n "$IMESSAGE_TO" ]; then
    osascript -e "
      tell application \"Messages\"
        set targetService to 1st account whose service type = iMessage
        set targetBuddy to participant \"${IMESSAGE_TO}\" of targetService
        send \"${full_msg}\" to targetBuddy
      end tell
    " 2>/dev/null || warn "iMessage send failed (check MAESTRO_IMESSAGE_TO setting)"
  fi
}

# ─── Intervention Gates ────────────────────────────────────────────────────
check_intervention() {
  # Gate 1: NEEDS_INTERVENTION file (created by Claude when it's stuck)
  # This is the v2 file-based signal — replaces all output text scanning.
  # Claude sessions are instructed to create this file with a reason string.
  if [ -f "${INTERVENTION_FILE}" ]; then
    local reason
    reason=$(cat "${INTERVENTION_FILE}" 2>/dev/null | head -5 | tr '\n' ' ' | cut -c1-200)
    warn "Claude signaled it needs intervention via file."
    warn "Reason: ${reason}"
    notify "Intervention Required" "Claude needs help: ${reason}"
    write_state "intervention_required" "true"
    write_state "intervention_reason" "\"${reason}\""
    # Move to PAUSE so the standard pause-wait loop handles it
    mv "${INTERVENTION_FILE}" "${ORCH_DIR}/PAUSE"
  fi

  # Gate 2: PAUSE file
  if [ -f "${ORCH_DIR}/PAUSE" ]; then
    warn "PAUSE file detected. Waiting for removal..."
    write_state "intervention_required" "true"
    notify "Paused" "Orchestrator paused. Remove PAUSE file to resume."
    while [ -f "${ORCH_DIR}/PAUSE" ]; do sleep 10; done
    write_state "intervention_required" "false"
    write_state "intervention_reason" "null"
    log "PAUSE file removed. Resuming."
    notify "Resumed" "Orchestrator resumed after PAUSE."
  fi

  # Gate 3: Consecutive failure limit
  local failures
  failures=$(read_state "consecutive_failures")
  if [ "${failures:-0}" -ge "$MAX_CONSECUTIVE_FAILURES" ]; then
    err "Hit ${MAX_CONSECUTIVE_FAILURES} consecutive failures. Auto-pausing."
    echo "Auto-paused: ${MAX_CONSECUTIVE_FAILURES} consecutive failures at $(date)" > "${ORCH_DIR}/PAUSE"
    write_state "intervention_required" "true"
    write_state "intervention_reason" '"Max consecutive failures reached"'
    notify "Auto-Paused: Failures" "${MAX_CONSECUTIVE_FAILURES} consecutive failures. Check logs."
    while [ -f "${ORCH_DIR}/PAUSE" ]; do sleep 10; done
    write_state "consecutive_failures" "0"
    write_state "intervention_required" "false"
    write_state "intervention_reason" "null"
  fi

  # Gate 4: STOP file = full stop
  if [ -f "${ORCH_DIR}/STOP" ]; then
    log "STOP file detected. Shutting down permanently."
    notify "Stopped" "STOP file detected. Orchestrator shutting down."
    rm -f "$LOCK_FILE"
    exit 0
  fi
}

# ─── Smart wait with intervention checks ───────────────────────────────────
smart_wait() {
  local seconds=$1 reason="$2"
  log "Waiting ${seconds}s — ${reason}"
  local elapsed=0
  while [ $elapsed -lt $seconds ]; do
    check_intervention
    sleep 10
    elapsed=$((elapsed + 10))
    if [ $((elapsed % 60)) -eq 0 ]; then
      log "  ... $((seconds - elapsed))s remaining (${reason})"
    fi
  done
}

# ─── Run a Claude Code session phase ───────────────────────────────────────
run_phase() {
  local phase_name="$1"
  local command_path="$2"
  local max_turns="$3"
  local phase_timeout="${4:-$MAX_IMPLEMENT_TIMEOUT}"

  local log_file="${LOG_DIR}/${phase_name}-$(date '+%Y%m%d-%H%M%S').json"
  local exit_code=0

  phase "PHASE: ${phase_name}"
  write_state "last_phase" "\"${phase_name}\""

  # Clear any stale intervention file before running
  rm -f "${INTERVENTION_FILE}"

  if $DRY_RUN; then
    log "[DRY-RUN] Would execute: cd ${PROJECT_DIR} && ${CLAUDE_CMD} -p \"/${phase_name}\" ${max_turns}"
    return 0
  fi

  set +e
  $TIMEOUT_CMD "${phase_timeout}" bash -c "
    cd '${PROJECT_DIR}' && \
    ${CLAUDE_CMD} ${CLAUDE_FLAGS} \
      -p '/${phase_name}' \
      ${max_turns} \
      ${OUTPUT_FORMAT} \
      2>&1
  " > "$log_file" 2>&1
  exit_code=$?
  set -e

  # ── Check if Claude created the intervention file during this phase ──
  if [ -f "${INTERVENTION_FILE}" ]; then
    local reason
    reason=$(cat "${INTERVENTION_FILE}" 2>/dev/null | head -5 | tr '\n' ' ' | cut -c1-200)
    warn "${phase_name}: Claude requested intervention via file"
    warn "Reason: ${reason}"
    notify "Intervention Required" "${phase_name}: ${reason}"
    mv "${INTERVENTION_FILE}" "${ORCH_DIR}/PAUSE"
    return 1
  fi

  # ── Parse exit code ──
  if [ $exit_code -eq 0 ]; then
    local sid
    sid=$(python3 -c "
import json, sys
try:
    lines = open('${log_file}').readlines()
    for line in reversed(lines):
        line = line.strip()
        if line:
            d = json.loads(line)
            if 'session_id' in d:
                print(d['session_id'])
                sys.exit(0)
    print('')
except: print('')
" 2>/dev/null || echo "")

    if [ -n "$sid" ]; then
      write_state "last_session_id" "\"${sid}\""
    fi

    log "${phase_name} completed successfully (exit 0)"
    write_state "consecutive_failures" "0"
    return 0

  elif [ $exit_code -eq 124 ]; then
    err "${phase_name} TIMED OUT after ${phase_timeout}s"
    write_state "last_error" "\"${phase_name} timed out\""
    notify "Timeout" "${phase_name} exceeded ${phase_timeout}s"
    return 1
  else
    err "${phase_name} FAILED with exit code ${exit_code}"
    tail -20 "$log_file" >> "${LOG_DIR}/orchestrator.log" 2>/dev/null || true
    write_state "last_error" "\"${phase_name} exited with code ${exit_code}\""
    notify "Failure" "${phase_name} failed (exit ${exit_code})"
    return 1
  fi
}

###############################################################################
#  MAIN LOOP
###############################################################################
main() {
  init_state

  log "╔══════════════════════════════════════════════════════════════╗"
  log "║  ${PROJECT_NAME} — Autonomous Orchestrator v2               ║"
  log "║  PID: $$                                                    ║"
  log "║  Project: ${PROJECT_DIR}                                    ║"
  log "║  Dry-run: ${DRY_RUN}  |  Run-once: ${RUN_ONCE}             ║"
  log "║  Timeout: ${TIMEOUT_CMD}                                    ║"
  if [ -n "$IMESSAGE_TO" ]; then
    log "║  iMessage: ${IMESSAGE_TO}                                   ║"
  else
    log "║  iMessage: disabled (set MAESTRO_IMESSAGE_TO to enable)   ║"
  fi
  log "║  Intervention: file-based (NEEDS_INTERVENTION)              ║"
  log "╚══════════════════════════════════════════════════════════════╝"

  notify "Started" "Autonomous orchestrator v2 running (PID $$). Dry-run: ${DRY_RUN}"

  local cycle=0

  while true; do
    cycle=$((cycle + 1))
    write_state "cycle_count" "$cycle"
    write_state "last_cycle_start" "\"$(date -u '+%Y-%m-%dT%H:%M:%SZ')\""
    update_heartbeat "cycle-start" "$cycle"

    log "═══════════════════════ CYCLE #${cycle} ═══════════════════════"
    check_intervention

    # ── PHASE 1: session-start ──────────────────────────────────────
    update_heartbeat "session-start" "$cycle"
    if ! run_phase "session-start" "${CLAUDE_DIR}/commands/session-start.md" "$MAX_TURNS_START" 3600; then
      warn "session-start failed. Backing off..."
      local f; f=$(read_state "consecutive_failures"); write_state "consecutive_failures" "$((${f:-0} + 1))"
      smart_wait "$PAUSE_BETWEEN_FAILURES" "failure back-off after session-start"
      continue
    fi

    # ── PHASE 2: session-implement ───────────────────────────────────
    update_heartbeat "session-implement" "$cycle"
    if ! run_phase "session-implement" "${CLAUDE_DIR}/commands/session-implement.md" "$MAX_TURNS_IMPLEMENT" "$MAX_IMPLEMENT_TIMEOUT"; then
      warn "session-implement failed. Backing off..."
      local f; f=$(read_state "consecutive_failures"); write_state "consecutive_failures" "$((${f:-0} + 1))"
      smart_wait "$PAUSE_BETWEEN_FAILURES" "failure back-off after session-implement"
      continue
    fi

    # Cool-down after implementation
    update_heartbeat "cool-down" "$cycle"
    smart_wait "$PAUSE_AFTER_IMPLEMENT" "cool-down after session-implement"

    # ── PHASE 3: session-end ────────────────────────────────────────
    update_heartbeat "session-end" "$cycle"
    if ! run_phase "session-end" "${CLAUDE_DIR}/commands/session-end.md" "$MAX_TURNS_END" 3600; then
      warn "session-end failed. Backing off..."
      local f; f=$(read_state "consecutive_failures"); write_state "consecutive_failures" "$((${f:-0} + 1))"
      smart_wait "$PAUSE_BETWEEN_FAILURES" "failure back-off after session-end"
      continue
    fi

    # ── WAIT: GitHub code review feedback window ──────────────────
    update_heartbeat "code-review-wait" "$cycle"
    smart_wait "$PAUSE_FOR_CODE_REVIEW" "waiting for GitHub review agent feedback"

    # ── CYCLE COMPLETE ────────────────────────────────────────────
    log "✓ Cycle #${cycle} complete. $(date)"
    notify "Cycle #${cycle} Complete" "All 3 phases finished. Starting next cycle."
    update_heartbeat "cycle-complete" "$cycle"

    if $RUN_ONCE; then
      log "Single-cycle mode. Exiting."
      exit 0
    fi

    if [ "$MAX_CYCLES" -gt 0 ] && [ "$cycle" -ge "$MAX_CYCLES" ]; then
      log "Reached max cycles (${MAX_CYCLES}). Exiting."
      notify "Max Cycles Reached" "Completed ${MAX_CYCLES} cycles. Stopping."
      exit 0
    fi
  done
}

main
