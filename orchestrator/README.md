# MAESTRO — Autonomous Claude Code Orchestrator

A generalized bash-based orchestration layer that runs your `session-start` → `session-implement` → `session-end` Claude Code commands in a perpetual 24/7 cycle with clean sessions, built-in pause windows, failure recovery, and intervention gates.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    ORCHESTRATOR LOOP                             │
│                                                                 │
│  ┌─────────────┐     ┌──────────────────┐     ┌─────────────┐  │
│  │session-start │────▶│session-implement  │────▶│ session-end  │  │
│  │ (plan/read)  │     │ (execute plan)   │     │ (PR/handoff) │  │
│  │ ~5-15 min    │     │ 5 min - 4 hrs    │     │ ~5-10 min    │  │
│  └─────────────┘     └──────────────────┘     └─────────────┘  │
│         ▲                                            │          │
│         │              ┌──────────────┐              │          │
│         │              │  5 min pause │              │          │
│         │              │  (cool-down)  │◀─────────────┘          │
│         │              └──────┬───────┘                         │
│         │              ┌──────▼───────┐                         │
│         │              │ 15 min wait  │                         │
│         │              │ (GH review)  │                         │
│         │              └──────┬───────┘                         │
│         └─────────────────────┘                                 │
│                                                                 │
│  INTERVENTION GATES checked between every phase:                │
│    • PAUSE file → wait for removal                              │
│    • STOP file → exit permanently                               │
│    • N consecutive failures → auto-pause                        │
│    • Claude signals INTERVENTION_NEEDED → auto-pause            │
└─────────────────────────────────────────────────────────────────┘
```

## How It Works

Each phase runs as an **independent `claude -p` (headless) invocation** — a brand new Claude Code session with clean context every time. This solves context rot and token bloat.

| Phase               | What Happens                                                                     | Headless Command                                                                                    |
| ------------------- | -------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| `session-start`     | Reads previous `session-end` output, plans next work, picks up from orchestrator | `claude --dangerously-skip-permissions -p "/session-start" --max-turns 50 --output-format json`     |
| `session-implement` | Executes the plan (code, tests, refactoring)                                     | `claude --dangerously-skip-permissions -p "/session-implement" --max-turns 80 --output-format json` |
| `session-end`       | Commits, pushes, creates PR, writes handoff notes                                | `claude --dangerously-skip-permissions -p "/session-end" --max-turns 50 --output-format json`       |

**Key**: Each invocation uses `-p` (headless/print mode), which runs Claude Code non-interactively and exits when done. The `--dangerously-skip-permissions` flag enables fully autonomous execution. Each run gets its own fresh session — no context leakage.

## File Structure

```
your-project/
├── .claude/
│   ├── commands/                    # Your slash commands
│   │   ├── session-start.md         # /session-start command
│   │   ├── session-implement.md     # /session-implement command
│   │   └── session-end.md           # /session-end command
│   ├── orchestrator/                # Orchestrator system
│   │   ├── orchestrator.sh          # Main loop script
│   │   ├── start.sh                 # tmux launcher + controls
│   │   ├── state.json               # Cycle state (auto-generated)
│   │   ├── PAUSE                    # Touch to pause (auto or manual)
│   │   ├── STOP                     # Touch to stop permanently
│   │   └── logs/
│   │       ├── orchestrator.log     # Main log
│   │       ├── session-start-*.json # Per-phase Claude output
│   │       ├── session-implement-*.json
│   │       └── session-end-*.json
│   ├── agents/
│   ├── skills/
│   ├── rules/
│   ├── memory/
│   └── settings.json
└── CLAUDE.md
```

## Installation

```bash
# From your project directory
cd /path/to/your/project

# Run the install wizard
bash orchestrator/install.sh

# Or set environment variables first
export MAESTRO_PROJECT_DIR="/path/to/your/project"
export MAESTRO_IMESSAGE_TO="your@email.com"
bash orchestrator/install.sh
```

The wizard will:

1. Create `.claude/` directory structure
2. Install orchestrator scripts
3. Create command placeholders
4. Initialize memory files
5. Set up .gitignore entries
6. Optionally install launchd plist for auto-start
7. Verify prerequisites (claude, python3, tmux, etc.)

## Usage

### Start (recommended: tmux)

```bash
# Launch in background tmux session
.claude/orchestrator/start.sh

# Attach to watch it work
.claude/orchestrator/start.sh attach

# Detach: Ctrl+B then D
```

### Control at runtime

```bash
# Pause after current phase completes
touch .claude/orchestrator/PAUSE

# Resume
rm .claude/orchestrator/PAUSE

# Stop permanently
touch .claude/orchestrator/STOP
# — or —
.claude/orchestrator/start.sh stop

# Check status
.claude/orchestrator/start.sh status

# Tail logs
.claude/orchestrator/start.sh logs
```

### Single cycle / dry run

```bash
# See what would happen without executing
.claude/orchestrator/orchestrator.sh --dry-run

# Run exactly one cycle then exit
.claude/orchestrator/orchestrator.sh --once
```

### Auto-start on login (macOS)

```bash
# Install launchd plist
cp orchestrator/com.maestro.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.maestro.plist

# Verify it's loaded
launchctl list | grep maestro

# View logs
log stream --predicate 'process == "orchestrator.sh"'
```

## Configuration

Configure via environment variables before running:

```bash
# Required: Set your project directory
export MAESTRO_PROJECT_DIR="/path/to/your/project"

# Optional: Set notification recipient
export MAESTRO_IMESSAGE_TO="your@email.com"

# Optional: Set project name for notifications
export MAESTRO_PROJECT_NAME="My Project"

# Optional: Set tmux session name
export MAESTRO_SESSION_NAME="my-orchestrator"

# Then run
.claude/orchestrator/start.sh
```

Or edit the top of `orchestrator.sh` to change timing:

```bash
PAUSE_AFTER_IMPLEMENT=300      # 5 min cool-down after implementation
PAUSE_FOR_CODE_REVIEW=900      # 15 min wait for GitHub review agents
PAUSE_BETWEEN_FAILURES=600     # 10 min back-off on failure
MAX_IMPLEMENT_TIMEOUT=14400    # 4 hour ceiling for session-implement
MAX_CONSECUTIVE_FAILURES=3     # Auto-pause after N failures
MAX_TURNS_START="--max-turns 50"
MAX_TURNS_IMPLEMENT="--max-turns 80"
MAX_TURNS_END="--max-turns 50"
```

## Command Contract

Your slash commands should follow this contract for the orchestrator to work seamlessly:

### `/session-start` should

1. Read `session-end`'s handoff notes (e.g., from a `.claude/orchestrator/handoff.md` file)
2. Check git status, current branch, open PRs
3. Plan the next unit of work
4. Write the plan to a known location (e.g., `.claude/orchestrator/current-plan.md`)
5. If nothing to do or human needed, create the intervention signal

### `/session-implement` should

1. Read the plan from `/session-start`
2. Execute: write code, run tests, fix issues
3. If stuck or needs human input, create the intervention signal

### `/session-end` should

1. Run tests, lint, type-check
2. Git commit with descriptive message
3. Push and create/update PR
4. Write handoff notes to `.claude/orchestrator/handoff.md`
5. If merge conflicts or review blockers, create the intervention signal

### Intervention Signal

When your slash commands need human help, create this file:

```bash
echo "Descriptive reason for intervention" > .claude/orchestrator/NEEDS_INTERVENTION
```

The orchestrator will:

1. Detect the file
2. Move it to `PAUSE`
3. Send an iMessage and macOS notification
4. Wait for you to remove the PAUSE file
5. Resume automatically when you're done

## Notifications

Built-in dual notification system:

- **macOS banner**: When you're at your desk
- **iMessage**: When you're away (if MAESTRO_IMESSAGE_TO is set)

Configure the recipient:

```bash
export MAESTRO_IMESSAGE_TO="your@email.com"
```

## Safety Features

1. **Lock file** prevents duplicate orchestrator instances
2. **Consecutive failure limit** auto-pauses after 3 failures
3. **Timeout ceiling** kills runaway `session-implement` after 4 hours
4. **PAUSE/STOP files** give you instant control
5. **Intervention signaling** catches Claude's help signals
6. **Per-phase JSON logs** preserve full output for debugging
7. **Smart wait** checks intervention gates every 10 seconds during pauses
8. **Heartbeat file** for external monitors

## Troubleshooting

| Symptom                        | Fix                                                               |
| ------------------------------ | ----------------------------------------------------------------- |
| "Orchestrator already running" | `rm .claude/orchestrator/orchestrator.lock` or kill stale PID     |
| Phase hangs forever            | Check `MAX_IMPLEMENT_TIMEOUT`; `timeout` command will kill it     |
| Claude not found               | Ensure `claude` is on PATH; check `CLAUDE_CMD` in orchestrator.sh |
| Rate limited                   | Increase `PAUSE_BETWEEN_FAILURES`; check Max subscription tier    |
| iMessage not sending           | Set `MAESTRO_IMESSAGE_TO` environment variable                    |
| Command files missing          | Check that `.claude/commands/` directory exists with stubs        |
| Stale sessions                 | Each phase runs fresh (`-p` mode); no session reuse by design     |

## Performance Tuning

For slower machines or APIs:

```bash
# Increase timeouts
MAX_IMPLEMENT_TIMEOUT=28800    # 8 hours instead of 4

# Reduce turns per phase
MAX_TURNS_START="--max-turns 30"
MAX_TURNS_IMPLEMENT="--max-turns 50"

# Increase pauses
PAUSE_BETWEEN_FAILURES=1200    # 20 min instead of 10 min
```

## Next Steps

1. Implement your `session-start`, `session-implement`, and `session-end` commands
2. Test with a dry run: `./.claude/orchestrator/orchestrator.sh --dry-run`
3. Run a single cycle: `./.claude/orchestrator/orchestrator.sh --once`
4. Start the full loop: `./.claude/orchestrator/start.sh`
5. Monitor with: `./.claude/orchestrator/start.sh logs`

## License

This is a generalized version of the TUEL AI Blueprint orchestrator, adapted for any project.
