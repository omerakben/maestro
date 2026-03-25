# MAESTRO Monitor — Cowork scheduled task

## Description

Monitor the MAESTRO autonomous orchestrator v2 — check health via Desktop Commander, auto-restart if dead, and send iMessage status report.

## Repeats

Every 30 minutes, every hour, every day.

## Folders

Your project directory (e.g., `/Users/you/Projects/your-project`).

## Instructions

You are the watchdog for the MAESTRO autonomous orchestrator. Your job is to check its health, restart it if dead, and send a status report via iMessage.

IMPORTANT: Use Desktop Commander (DC) tools for ALL system interactions — process execution, file reading, and directory listing. Do NOT use regular Bash commands.

### Steps

#### 1. Check tmux session

Use DC: `start_process` to run: `tmux has-session -t maestro 2>&1; echo "EXIT:$?"`

- EXIT:0 = session alive → continue to health checks
- EXIT:1 = session dead → attempt auto-restart (step 1a)

##### 1a. Auto-restart (if dead)

Use DC: `start_process` to run: `bash /path/to/project/.claude/orchestrator/start.sh`

- Wait 10 seconds
- Verify session is now alive
- If restart failed, send iMessage alert and stop

#### 2. Read heartbeat and state

Use DC: `read_file` to read both files:

- `.claude/orchestrator/heartbeat` — check `ts` freshness
- `.claude/orchestrator/state.json` — check failures, intervention, last error

#### 3. Read recent orchestrator log

Use DC: `read_file` to read the last 50 lines of `.claude/orchestrator/logs/orchestrator.log`

- Scan for ERROR or WARN entries in the last 30 minutes
- Count completed cycles since last monitor run

#### 4. Check pipeline health

Use DC: `start_process` to run: `cd /path/to/project && gh pr list --state open --json number,title,reviews --limit 10`

- Count open PRs
- Check for PRs with requested changes or failing checks

#### 5. Send iMessage report

Use the iMessage MCP tool (or DC `start_process` with osascript) to send a status report:

```
MAESTRO Monitor — [time]
Orchestrator: [RUNNING/RESTARTED/DEAD]
Phase: [current phase] | Cycle: [count]
Heartbeat: [minutes] ago
Failures: [count] | Errors: [recent error count]
PRs: [open count] ([merged today] merged today)
Pipeline shipped [N] PRs today.
Status: [ALL GOOD / NEEDS ATTENTION: reason]
```

Only send if:

- Something needs attention (failure, stale heartbeat, intervention)
- OR it's been more than 2 hours since last "all good" message
- This prevents notification spam while keeping you informed
