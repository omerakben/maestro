# MAESTRO Gatekeeper — Cowork scheduled task

## Description

Check the MAESTRO orchestrator health every 30 minutes. Read the heartbeat file, state.json, and intervention signals via Desktop Commander. Report status and catch stuck or dead orchestrator processes.

## Repeats

Every 30 minutes, every hour, every day.

## Folders

Your project directory (e.g., `/Users/you/Projects/your-project`).

## Instructions

You are the gatekeeper for the MAESTRO autonomous orchestrator. Your job is to check its health and alert the user if something is wrong.

IMPORTANT: Use Desktop Commander (DC) tools for ALL system interactions — process execution, file reading, and directory listing. Do NOT use regular Bash commands.

### Steps

#### 1. Check tmux session

Use DC: `start_process` to run: `tmux has-session -t maestro 2>&1; echo "EXIT:$?"`

- EXIT:0 = session alive
- EXIT:1 = session dead → report and attempt restart

#### 2. Read heartbeat file

Use DC: `read_file` to read `.claude/orchestrator/heartbeat`

- Parse JSON: check `ts` field
- If older than 45 minutes → orchestrator may be stuck
- Report: phase, cycle number, timestamp

#### 3. Read state.json

Use DC: `read_file` to read `.claude/orchestrator/state.json`

- Check `intervention_required` — if true, report the reason
- Check `consecutive_failures` — if > 0, report count
- Check `last_error` — report if present

#### 4. Check intervention files

Use DC: `list_directory` on `.claude/orchestrator/`

- If `PAUSE` exists → report "orchestrator is paused"
- If `STOP` exists → report "orchestrator stopped"
- If `NEEDS_INTERVENTION` exists → report contents

#### 5. Check git status

Use DC: `start_process` to run: `cd /path/to/project && git status --porcelain | head -20`

- Report uncommitted changes count
- Check for open PRs: `gh pr list --state open --limit 5`

#### 6. Report

Compile a status report:

```
MAESTRO Gatekeeper Report — [time]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━
tmux session: RUNNING / DEAD
Orchestrator PID: [pid] (alive/stale)
Current phase: [phase]
Cycle count: [count]
Last heartbeat: [time] ([minutes] ago)
Failures: [count]
Intervention: [yes/no — reason]
Git: [clean / N uncommitted changes]
Open PRs: [count]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Status: ALL GOOD / NEEDS ATTENTION
```

If anything needs attention, flag it clearly. If the orchestrator is dead, offer to restart it.
