#!/usr/bin/env bash
###############################################################################
#  Launch the orchestrator inside a detached tmux session
#
#  Generalized version — configurable project dir
#
#  Usage:
#    ./start.sh          # Start orchestrator in tmux
#    ./start.sh attach   # Start and immediately attach
#    ./start.sh stop     # Gracefully stop
#    ./start.sh status   # Show status
#    ./start.sh logs     # Tail orchestrator logs
###############################################################################

# Get project directory from environment or use current directory
PROJECT_DIR="${MAESTRO_PROJECT_DIR:-.}"
SESSION_NAME="${MAESTRO_SESSION_NAME:-maestro-orchestrator}"
ORCH_DIR="${PROJECT_DIR}/.claude/orchestrator"
SCRIPT="${ORCH_DIR}/orchestrator.sh"

case "${1:-start}" in
  start|"")
    if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
      echo "Session '${SESSION_NAME}' already running."
      echo "   Attach: tmux attach -t ${SESSION_NAME}"
      echo "   Stop:   $0 stop"
      exit 1
    fi
    echo "Starting orchestrator in tmux session '${SESSION_NAME}'..."
    tmux new-session -d -s "$SESSION_NAME" -c "$PROJECT_DIR" "bash ${SCRIPT} 2>&1 | tee -a ${ORCH_DIR}/logs/tmux-$(date +%Y%m%d).log"
    echo "Running. Commands:"
    echo "   Attach:  tmux attach -t ${SESSION_NAME}"
    echo "   Detach:  Ctrl+B, then D"
    echo "   Logs:    $0 logs"
    echo "   Pause:   touch ${ORCH_DIR}/PAUSE"
    echo "   Resume:  rm ${ORCH_DIR}/PAUSE"
    echo "   Stop:    $0 stop"
    ;;

  attach)
    if ! tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
      echo "No running session. Starting..."
      tmux new-session -s "$SESSION_NAME" -c "$PROJECT_DIR" "bash ${SCRIPT} 2>&1 | tee -a ${ORCH_DIR}/logs/tmux-$(date +%Y%m%d).log"
    else
      tmux attach -t "$SESSION_NAME"
    fi
    ;;

  stop)
    echo "Sending graceful stop signal..."
    echo "Stopped by user at $(date)" > "${ORCH_DIR}/STOP"
    sleep 3
    if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
      tmux send-keys -t "$SESSION_NAME" C-c
      sleep 2
      tmux kill-session -t "$SESSION_NAME" 2>/dev/null || true
    fi
    rm -f "${ORCH_DIR}/STOP" "${ORCH_DIR}/orchestrator.lock"
    echo "Stopped."
    ;;

  status)
    echo "═══════════════════════════════════════"
    echo "  Orchestrator Status"
    echo "═══════════════════════════════════════"
    if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
      echo "  tmux session: RUNNING"
    else
      echo "  tmux session: NOT RUNNING"
    fi
    if [ -f "${ORCH_DIR}/orchestrator.lock" ]; then
      local_pid=$(cat "${ORCH_DIR}/orchestrator.lock" 2>/dev/null)
      if kill -0 "$local_pid" 2>/dev/null; then
        echo "  Process PID:  ${local_pid} (alive)"
      else
        echo "  Process PID:  ${local_pid} (stale lock)"
      fi
    else
      echo "  Lock file:    None"
    fi
    if [ -f "${ORCH_DIR}/PAUSE" ]; then
      echo "  Paused:       YES — $(cat "${ORCH_DIR}/PAUSE")"
    else
      echo "  Paused:       No"
    fi
    if [ -f "${ORCH_DIR}/state.json" ]; then
      echo ""
      echo "  State:"
      python3 -c "
import json
with open('${ORCH_DIR}/state.json') as f:
    d = json.load(f)
for k,v in d.items():
    print(f'    {k}: {v}')
" 2>/dev/null || echo "    (unable to parse)"
    fi
    echo "═══════════════════════════════════════"
    ;;

  logs)
    echo "Tailing orchestrator log (Ctrl+C to stop)..."
    tail -f "${ORCH_DIR}/logs/orchestrator.log"
    ;;

  *)
    echo "Usage: $0 {start|attach|stop|status|logs}"
    exit 1
    ;;
esac
