# Getting started with MAESTRO

This guide walks you through setting up MAESTRO on your first project. Total time: about 30 minutes.

## Before you start

You need:

- macOS (Linux planned)
- Claude Code CLI installed and authenticated (`claude --version` should work)
- Claude Max subscription (Opus 4.6 needs high rate limits)
- Codex CLI installed (`codex --version`) — for cross-AI verification
- tmux installed (`brew install tmux`)
- GitHub CLI installed (`gh auth status` should show logged in)
- A project with a git repo

## Step 1: Clone MAESTRO into your project

```bash
cd /path/to/your/project

# Clone the template
git clone https://github.com/mustafaakben/maestro.git .maestro-setup

# Run the installer
bash .maestro-setup/orchestrator/install.sh
```

The installer creates a `.claude/` directory in your project with all the MAESTRO components. It asks for:

- Your project directory path
- iMessage recipient for notifications
- Whether to install launchd auto-start

## Step 2: Customize your project context

Edit `.claude/memory/project-context.md`:

```markdown
# Project context

## What we're building
[Your project description — 2-3 sentences]

## Tech stack
[List your actual stack: frontend, backend, database, etc.]

## Current status
[Where are you? Planning? MVP? Production?]

## Constraints
[Budget, compliance, deadlines, team size]
```

## Step 3: Customize your rules

The installer creates 8 default rules in `.claude/rules/`. Review each one and adjust:

- `01-security.md` — Add your specific security requirements
- `02-clean-code.md` — Adjust thresholds if needed (20-line functions may be too strict for some codebases)
- `05-git-workflow.md` — Update branch names to match your branching strategy

If you have compliance requirements (HIPAA, GDPR, SOC 2), edit `.claude/agents/compliance-detector.md` to configure the right framework.

## Step 4: Write your session commands

The installer creates placeholder commands in `.claude/commands/`. These are the core of MAESTRO — they define what happens in each phase.

The default templates work for most projects. Customize them by:

1. Reading `commands/README.md` for the full command contract
2. Adding your project-specific Context7 library IDs to `/session-start` Phase 4
3. Adding your test/lint/build commands to `/session-end` Phase 4
4. Adding your compliance checks to `/session-end` Phase 2

## Step 5: Test with a dry run

```bash
.claude/orchestrator/orchestrator.sh --dry-run
```

This prints what would happen without executing anything. Verify the paths and commands look right.

## Step 6: Run a single cycle

```bash
.claude/orchestrator/orchestrator.sh --once
```

This runs one complete plan → implement → verify cycle. Watch the output. The first cycle usually takes 20-40 minutes depending on project complexity.

## Step 7: Launch the orchestrator

```bash
.claude/orchestrator/start.sh
```

This starts the perpetual loop in a tmux session. Detach with `Ctrl+B` then `D`. The orchestrator will:

- Plan work (session-start)
- Execute the plan (session-implement)
- Wait 5 minutes (cool-down)
- Verify and ship (session-end)
- Wait 15 minutes (GitHub review window)
- Repeat

## Step 8: Set up Cowork monitoring (optional)

If you use Claude Desktop Cowork, create two scheduled tasks:

1. **Gatekeeper** — Copy contents of `cowork/gatekeeper.md` into a new scheduled task. Set to repeat every 30 minutes.
2. **Monitor** — Copy contents of `cowork/monitor.md` into a new scheduled task. Set to repeat every 30 minutes.

These watch the orchestrator and alert you via iMessage if something goes wrong.

## Step 9: Set up GitHub reviewers (optional)

Follow `.github/gemini-copilot-setup.md` to add Gemini and Copilot as automatic PR reviewers. This gives you four AI models cross-checking every change.

## Daily workflow

Once MAESTRO is running, your day looks like this:

**Morning**: Check iMessage for overnight status. Review any PRs that need your approval. Leave feedback if needed — the next cycle picks it up automatically.

**During work**: The orchestrator runs in the background. Check progress with `.claude/orchestrator/start.sh status`. Pause if you need to do manual work: `touch .claude/orchestrator/PAUSE`.

**End of day**: Check the session tracker (`.claude/sessions/SESSION_TRACKER.md`) for a summary of what was accomplished. The orchestrator keeps running overnight.

## Common first-time issues

**"session-start fails immediately"**: Usually means the command files reference tools or paths that don't exist. Check `.claude/commands/session-start.md` and make sure all file paths match your project.

**"No changes to commit"**: The first cycle might not produce code if the planning phase determines it needs more context. Check the START.md file in the session folder.

**"Rate limited"**: Opus 4.6 with 80 max turns can hit rate limits on Claude Max. The orchestrator backs off automatically. If it happens often, reduce `MAX_TURNS_IMPLEMENT` from 80 to 50.

**"iMessage not sending"**: Make sure `MAESTRO_IMESSAGE_TO` is set and the Messages app on your Mac is signed in with your Apple ID.
