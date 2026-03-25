# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

MAESTRO (Multi-Agent Engineering Studio for Autonomous Real-time Operations) is an open-source template for building autonomous AI development studios. It is not a running application — it is a configuration/template system that gets copied into target projects.

The core loop: an orchestrator bash script runs perpetual `/session-start` (plan) -> `/session-implement` (execute) -> `/session-end` (review & ship) cycles using Claude Code CLI in headless mode. Between cycles, it waits for GitHub PR review feedback from Gemini and Copilot before starting the next planning phase.

Extracted from the production orchestrator behind TUEL AI, a FERPA-compliant multi-tenant tutoring platform. That system has run 100+ autonomous sessions, shipping PRs through multi-AI review gates 24/7.

## Repository structure

- `orchestrator/` — Bash scripts that drive the autonomous loop (`orchestrator.sh`, `start.sh`, `install.sh`, launchd plist)
- `commands/` — Three session lifecycle slash commands (session-start, session-implement, session-end)
- `cowork/` — Scheduled task definitions for Claude Desktop (gatekeeper, monitor, frontier-evolve)
- `.claude/agents/` — 5 verification agents (compliance, security, release-readiness, research-validator, code-simplicity)
- `.claude/rules/` — 8 engineering rules (security, clean-code, DRY, SOLID, git-workflow, documentation, research-before-code, docs-first)
- `.claude/memory/` — Persistent context files (project-context, progress-tracker, lessons-learned, session-log)
- `.claude/codex/` — Codex co-worker integration config (production uses `.codex/` at project root with `gpt-5-codex` model)
- `.claude/hooks/settings.json` — PreToolUse/PostToolUse/Stop hooks
- `.claude/sessions/` — Session audit trail with SESSION_TRACKER.md index
- `.claude/templates/` — Starter templates for CLAUDE.md, project config, .claudeignore
- `.github/workflows/pr-checks.yml` — CI pipeline (lint, typecheck, test, security, docs, conformance)

## How the orchestrator works

`orchestrator.sh` is the main loop. It runs each session phase as a fresh `claude -p` call with `--dangerously-skip-permissions --model claude-opus-4-6 --output-format json`. Key mechanics:

- **State tracking**: `state.json` in `.claude/orchestrator/` tracks cycle count, failures, last phase, intervention status
- **Heartbeat**: JSON written each phase for external monitors — contains PID, phase, cycle, UTC timestamp
- **Intervention signals**: File-based — `NEEDS_INTERVENTION` (Claude creates when stuck), `PAUSE` (human pauses), `STOP` (graceful shutdown)
- **Failure handling**: Backs off 10 min on phase failure, auto-pauses after 3 consecutive failures
- **Timeouts**: 1h for session-start/end, 4h for session-implement
- **Max turns**: session-start 50, session-implement 80, session-end 50
- **Lock file**: Single-instance guard via PID in `.claude/orchestrator/orchestrator.lock`
- **Session ID capture**: Parses JSON output from `claude -p` to extract `session_id` for state tracking
- **Smart wait**: All waits check intervention gates every 10 seconds, so PAUSE/STOP files take effect within 10s

`start.sh` wraps orchestrator.sh in tmux with subcommands: `start`, `attach`, `stop`, `status`, `logs`.

### Production runtime behavior (from TUEL AI)

In practice the orchestrator completes cycles every ~30-40 minutes:
- session-start: ~15-18 min (planning with 50 turns)
- session-implement: ~15-20 min (coding with 80 turns)
- cool-down: 5 min
- session-end: ~10-15 min (review with 50 turns)
- code-review-wait: 15 min (for Gemini/Copilot to review the PR)

Abandoned sessions are normal — the orchestrator creates a session folder in session-start, but if the session hits a blocker early (no work to do, PR gate blocks new planning), session-implement may find nothing to implement. The next cycle's session-end cleans up abandoned folders. In production, ~10% of sessions are abandoned this way.

## Session lifecycle

Each cycle produces a session folder in `.claude/sessions/Session_Mon_DD_YYYY_##/` with three files:

1. **START.md** — Plan: PR review gate check, context loading from memory files + previous END.md, documentation verification via Context7, three-source research (spec + codebase + library docs), task breakdown with agent assignments and acceptance criteria, Codex pair review of the plan
2. **IMPLEMENT.md** — Execution: wave-based agent deployment in dependency order, VP review between waves (grep verification of agent-reported data), verification sweep with code-simplicity and security agents, Codex parallel work
3. **END.md** — Review: plan-vs-actual comparison against START.md, all verification agents deployed, rule compliance sweep, quality commands (lint/typecheck/test), memory file updates, PR creation and push, "Next Session Should" section that feeds the next session-start

Context flows between sessions via END.md -> next START.md. The SESSION_TRACKER.md provides the master index with session number, date, sprint, phase reached, summary, and PR link.

### Model policy (non-negotiable)

All Claude agents use Opus 4.6. No Sonnet. No Haiku. In production (Session 55), Sonnet research agents produced cascading data errors — wrong screenshot counts (19 vs actual 41), wrong line ranges (329-386 vs actual 333-388) — requiring 3 fix cycles and 15 review comments. The cost of debugging Sonnet mistakes exceeded the cost of running Opus by 100x.

This is enforced at multiple levels:
- `orchestrator.sh`: `--model claude-opus-4-6` in CLAUDE_FLAGS
- Session commands: explicit MODEL POLICY blocks
- Agent frontmatter: `model: opus`
- Agent tool calls: never pass `model: "sonnet"` or `model: "haiku"`

### Data verification principle

Never trust agent-reported counts or line numbers. Agents process context sequentially and treat identical patterns as "already handled" after the first match. VP grep verification after every agent wave catches these errors. In production, this catches ~3-5 missed items per rename session.

## Key architectural decisions

- **File-based signaling** over output text scanning — the orchestrator reads intervention files, not Claude's stdout. The v1 output-scanning approach had false positives when Claude's text output contained intervention keywords.
- **Wave-based agent deployment** — tasks execute in dependency order, with VP review between waves. Not all at once — dependent tasks wait for their blockers.
- **Multi-model verification** — Claude writes code, Codex (GPT-5.3) cross-checks with different training biases, Gemini + Copilot review PRs independently on GitHub.
- **PR review gate** — `/session-start` Phase 0 checks for open PR review comments before starting new work. No new planning begins until the pipeline is clean.
- **Branch strategy**: `local-dev` -> `staging` -> `main`. All work on `local-dev`, PRs target `staging`. No feature branches. After staging approval, promote `staging -> main`.
- **`.claudeignore` for orchestrator isolation** — Prevents Claude sessions from reading orchestrator code, which contains intervention signal keywords that would cause false-positive triggers.

## Hooks (production format)

The template's `.claude/hooks/settings.json` uses a simplified format. In production, hooks use the Claude Code settings.json schema:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "echo 'REMINDER: Before writing code, verify against (1) spec, (2) reference code, (3) library docs.'"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "echo 'Post-write check: Ensure tenant scoping on DB queries, audit logging, max 20 lines/function, max 300 lines/file.'"
          }
        ]
      }
    ],
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "echo 'Session ending. Update memory files and session folder.'"
          }
        ]
      }
    ]
  }
}
```

## Codex co-worker integration

Codex serves as an independent AI alongside Claude in every session phase:

| Session Phase | Codex Role | Purpose |
|---|---|---|
| `/session-start` | Pair Planner | Reviews implementation plan, flags blind spots |
| `/session-implement` | Pair Implementer | Works in parallel on independent tasks, background research |
| `/session-end` | Pair Reviewer | Independent code review from different model perspective |

Production config (`.codex/config.toml` at project root):
- Model: `gpt-5-codex` with `model_reasoning_effort = "xhigh"`
- MCP servers: Context7 (library docs), Playwright (E2E verification)
- Sandbox: workspace-write with network access
- Max 4 threads, 2 depth

The Codex review can be skipped for pure mechanical refactors that follow established patterns (the production system skips it ~20% of the time for trivial extractions).

## Environment variables

Defined in `.env.example`:

```
MAESTRO_PROJECT_DIR     — Target project path (required)
MAESTRO_IMESSAGE_TO     — iMessage recipient for notifications (optional)
MAESTRO_PROJECT_NAME    — Branding in notifications (default: MAESTRO)
MAESTRO_SESSION_NAME    — tmux session name (default: maestro-orchestrator)
```

The production system hardcodes `PROJECT_DIR` in `orchestrator.sh` rather than using env vars. Both approaches work — env vars are more portable, hardcoding is simpler.

## Cowork scheduled tasks

Three tasks run in Claude Desktop independently of the orchestrator:

- **Gatekeeper** (30 min) — Reads heartbeat/state via Desktop Commander, checks tmux session, reports status. Flags stale heartbeats (>45 min), intervention files, consecutive failures.
- **Monitor** (30 min) — Same checks plus auto-restart if dead and no STOP file exists. Sends iMessage summaries. Suppresses "all good" notifications if last sent <2 hours ago.
- **Frontier Evolve** (daily) — Scans Anthropic docs/changelogs for Claude Code updates, applies to CLAUDE.md and settings. Logs breaking changes to lessons-learned.md.

Both Gatekeeper and Monitor use Desktop Commander (DC) tools for all system interactions — not regular Bash commands. This is because they run in Claude Desktop's Cowork mode, not in a terminal.

## Customization guide (from production learnings)

### Rules

The template ships with 8 generic rules. In production, TUEL AI uses 13 domain-specific rules — the generic ones (SOLID, DRY, clean-code, git-workflow, documentation, research-before-code, docs-first) plus domain rules (FERPA compliance, service boundaries, Python/FastAPI standards, TypeScript/Next.js standards, blueprint-first workflow, MVP feature parity).

Add domain-specific rules as `rules/NN-your-domain.md`. Number them sequentially. Each rule should have an "Applies to" header, code examples, and a checklist.

### Agents

The template ships with 5 agents. Production adds a 6th (SOC 2 compliance). Add agents as `.claude/agents/your-agent.md` with markdown defining the role, trigger conditions, and verification checklist.

### Commands

The template ships with 3 session commands. Production adds 4 more: `/trace-feature` (trace a feature ID through all blueprint layers), `/validate-blueprint` (cross-document consistency), `/new-adr` (create Architecture Decision Record), `/mvp-reference` (look up MVP implementation patterns).

### Skills

The template ships with 1 skill (documentation-first). Production uses 5 domain-specific skills: documentation-first-workflow, fastapi-service-patterns, multi-tenant-patterns, rag-pipeline-patterns, blueprint-navigator. Skills use `globs` frontmatter to auto-trigger on file patterns.

### Memory files

The template ships with 4 memory files. Production adds `MEMORY.md` as a memory index and uses frontmatter-based memory files (e.g., `feedback_opus_only_policy.md` with `type: feedback` frontmatter). The `MEMORY.md` index enables Claude Code's auto-memory system to discover relevant memories without reading all files.

## When modifying this repo

- Session commands in `commands/` are markdown files with YAML frontmatter (`description` field) — Claude Code loads them as slash commands
- Rules in `.claude/rules/` are numbered 01-08 and loaded as project context by Claude Code automatically
- Agent specs in `.claude/agents/` define verification agent behavior via markdown prompts
- The orchestrator script uses `python3` for JSON state management — it is a hard dependency
- `install.sh` is an interactive wizard that copies orchestrator files into the target project's `.claude/orchestrator/` directory
- The `.claudeignore` created by install prevents Claude from reading orchestrator internals during sessions — this is critical for preventing false-positive intervention triggers
- The `settings.json` in `.claude/hooks/` uses a simplified schema — see the "Hooks" section above for the production format that should be in `.claude/settings.json`

## CI pipeline

`.github/workflows/pr-checks.yml` runs on PRs to main/staging/develop:
- Code quality: `npm ci`, `npm run lint`, `npm run typecheck`, `npm test`
- Security: TruffleHog secret scan, `npm audit`
- Documentation: CHANGELOG.md must be updated
- Conformance: PR title must match conventional commit format (`type(scope): description`)
- Performance: No `console.log`/`console.warn` in `src/`

All 5 jobs must pass for the final `gates` job to succeed. The pipeline is a template — adapt the commands to your project's package manager and test framework.

## Production lessons learned

Key findings from 100+ sessions running on TUEL AI:

1. **Squash-merge creates divergence** — For multi-phase rename sprints, use regular merge so subsequent cleanup PRs merge cleanly. Squash-merge replaces N commits with 1 new commit, causing conflicts on identical changes.
2. **Agent pattern blindness on identical code blocks** — When a file contains multiple identical patterns, agents rename only the first and report all as done. VP grep verification catches this.
3. **START.md scope gaps are expected** — Planning from PR review comments alone misses derivative variable names. Accept this and use grep sweeps as the safety net.
4. **Drizzle Kit table rename bug** — `db:push` crashes on table renames. Use raw SQL `ALTER TABLE ... RENAME TO` instead.
5. **Bulk renames preempt review comments** — Thorough `sed` renames catch most identifier inconsistencies. Budget 30 min instead of 2 hours for review sessions after bulk renames.
6. **~10% session abandonment is normal** — Sessions that find no work or hit PR gate blocks early produce empty session folders. The next cycle's session-end cleans them up.
7. **Codex pair review pays off on logic** — Skip for mechanical refactors (type/function extraction), keep for anything involving business logic, security, or data flow.
