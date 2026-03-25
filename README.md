<p align="center">
  <img src="docs/diagrams/maestro-banner.png" alt="MAESTRO" width="800"/>
</p>

<p align="center">
  <strong>Multi-Agent Engineering Studio for Autonomous Real-time Operations</strong>
</p>

<p align="center">
  <a href="#in-production">In Production</a> •
  <a href="#quick-start">Quick Start</a> •
  <a href="#system-architecture">Architecture</a> •
  <a href="#the-orchestrator-loop">Orchestrator</a> •
  <a href="#project-lifecycle">Lifecycle</a> •
  <a href="docs/GETTING_STARTED.md">Full Setup Guide</a>
</p>

---

MAESTRO is an open-source template for building fully autonomous AI development studios. It runs Claude Opus 4.6 as the primary orchestrator — the "VP of Engineering" — with Codex (GPT-5.3), Gemini, and Copilot as independent cross-check reviewers. The system operates 24/7 in a tmux session, executes three-phase development cycles, pushes code through PR review gates, and sends you iMessage updates while you sleep.

Extracted from the production orchestrator behind [TUEL AI](https://tuel.ai/), a FERPA-compliant multi-tenant tutoring platform. Every component in this repo ran real sessions, caught real bugs, and shipped real code.

## What you get

- **Autonomous orchestrator** — bash script running perpetual plan → implement → verify cycles in tmux
- **4 AI models working together** — Claude Opus 4.6 (primary), Codex/GPT-5.3 (independent review), Gemini + Copilot (GitHub PR reviewers)
- **5 verification agents** — compliance, security, release-readiness, research-validator, code-simplicity
- **8 engineering rules** — security, clean code, DRY, SOLID, git workflow, documentation, research-before-code, docs-first
- **3 session commands** — `/session-start` (plan), `/session-implement` (execute), `/session-end` (review & ship)
- **Persistent memory system** — project context, progress tracker, lessons learned, session log
- **Cowork scheduled tasks** — gatekeeper (health checks every 30 min), monitor (auto-restart + iMessage reports), frontier-evolve (daily Claude updates)
- **macOS launchd integration** — auto-start on boot, survive reboots
- **File-based intervention** — drop a PAUSE, STOP, or NEEDS_INTERVENTION file to control the orchestrator without killing it
- **iMessage notifications** — get status updates on your phone via osascript

---

## In production

MAESTRO runs the TUEL AI rebuild — 100+ autonomous sessions, 150+ PRs shipped, 826 passing tests. These screenshots are from the live system.

### The orchestrator script running in VS Code

<p align="center">
  <img src="docs/diagrams/production-orchestrator.png" alt="Orchestrator running in VS Code" width="800"/>
</p>

The orchestrator bash script open in VS Code alongside the TUEL AI Blueprint file tree. The `.claude/orchestrator/` directory contains the runtime files — logs, state, heartbeat, lock.

### A real session START.md

<p align="center">
  <img src="docs/diagrams/production-session.png" alt="Real session START.md" width="800"/>
</p>

Session 7 (Feb 20, 2026): Voice Kill List — MVP Codebase Elimination. The START.md shows the session metadata table, context summary, previous session reference, scope boundary, and estimated PR size (~3,500 lines deleted). Every session follows this exact format.

### Codex co-worker instructions

<p align="center">
  <img src="docs/diagrams/production-codex.png" alt="Codex project instructions" width="800"/>
</p>

The Codex instructions file gives GPT-5.3 full project context — architecture, constraints, 13 rules, and its role as pair planner/implementer/reviewer alongside Claude Opus 4.6.

### iMessage notifications from the orchestrator

<p align="center">
  <img src="docs/diagrams/imessage-orchestrator.png" alt="iMessage orchestrator notifications" width="280"/>
  &nbsp;&nbsp;
  <img src="docs/diagrams/imessage-gatekeeper.png" alt="iMessage gatekeeper and monitor reports" width="280"/>
  &nbsp;&nbsp;
  <img src="docs/diagrams/imessage-evolution.png" alt="iMessage system evolution" width="280"/>
</p>

**Left**: Orchestrator lifecycle — started, cycle complete, intervention required (content moderation block), auto-restart.

**Center**: Gatekeeper and Monitor reports — failure notifications with rate limit context, health checks with cycle/heartbeat data, PR merge summaries ("merged today #144, #146, #148").

**Right**: System evolution — v1 false-positive intervention (Claude read orchestrator code containing signal strings), v2 fix (file-based signaling + `.claudeignore`), Monitor detecting dead process and requesting manual restart.

---

## System architecture

<p align="center">
  <img src="docs/diagrams/system-architecture.png" alt="System Architecture" width="800"/>
</p>

Four environments work together:

**Local PC** holds the project codebase, `.claude/` configuration (rules, agents, memory, skills, hooks), the orchestrator bash scripts, and local plugins. This is where the code lives on disk.

**Claude Code CLI** is the bridge. It connects Local PC to Desktop Claude, executing commands, running agents, and streaming results. The orchestrator calls `claude -p` with session commands to drive each phase.

**Desktop Claude** is the autonomous engine. It runs Cowork mode with Dispatch and Schedule capabilities. Two scheduled tasks — the Gatekeeper (every 30 min) and the Monitor (every 30 min) — watch the orchestrator's health, check `state.json` for heartbeat staleness, and restart the process if it dies. Desktop Claude also has access to MCP servers, plugins (including Codex), skills, hooks, rules, agents, and persistent MCP memory.

**GitHub** is the version control layer. Gemini and Copilot are configured as automated PR reviewers. When the orchestrator pushes a PR at the end of `/session-end`, both AIs review the code independently. The next `/session-start` cycle checks for review comments and addresses them before starting new work.

### Desktop Claude capabilities

The orchestrator uses these Desktop Claude features:

| Category  | Tools                                                  |
| --------- | ------------------------------------------------------ |
| Execution | Dispatch, Schedule, Cowork                             |
| Context   | MCP servers, Connectors, MCP Memory                    |
| Quality   | Skills, Hooks, Rules, Agents                           |
| AI        | Maestro Prompts, Orchestrator Commands, Plugin (Codex) |

---

## The orchestrator loop

<p align="center">
  <img src="docs/diagrams/orchestrator-loop.png" alt="The Orchestrator Loop" width="800"/>
</p>

The orchestrator runs a perpetual cycle of three commands. Each cycle produces a session folder with `START.md`, `IMPLEMENT.md`, and `END.md` files documenting what happened.

### /session-start (plan mode)

Maestro enters planning mode. It reads project memory (context, progress, lessons learned), checks for unresolved PR review comments from the previous cycle, loads the current sprint plan, and scopes the next piece of work.

During planning, Maestro triggers specialized agents and the Codex plugin to get second opinions on the implementation approach. It fetches current library documentation via Context7, verifies API signatures against the spec, and produces a detailed implementation plan.

The plan goes into `START.md`. Maestro never touches code during this phase — it only reads, researches, and plans.

### /session-implement (execution mode)

Maestro grabs the plan from `/session-start` and begins execution. It deploys agents in waves — not all at once — starting with the highest-priority tasks.

Multiple agents run in parallel where tasks are independent. Maestro coordinates, reviews intermediate output between waves, and adjusts the plan if agents discover issues.

Once agents complete implementation, Maestro assigns Codex and Opus verification agents to cross-check the work. These verification agents run the project's rules (security, clean code, SOLID) and skills (documentation-first workflow) against the new code.

When the cycle completes, Maestro updates session notes, terminates the implementation phase, and creates plan notes for the `/session-end` review.

### /session-end (review & PR mode)

Maestro calls quality plugins (code-reviewer, rule checker) and verification agents (compliance detector, security auditor, release-readiness checker). It runs the project's quality commands (lint, typecheck, test).

If anything fails, Maestro iterates — fixing issues and re-running checks until PR standards are met. Once all gates pass, it documents everything in `END.md`, updates project memory, creates the PR, and pushes to the remote.

The PR triggers Gemini and Copilot reviews on GitHub. The orchestrator then enters a cooldown period before the next cycle begins at `/session-start`, where it picks up any review feedback.

### The continuous loop

```
┌─────────────────────────────────────────────────────┐
│                                                     │
│  /session-start ──→ /session-implement ──→ /session-end
│       ↑                                        │    │
│       └────────── cooldown + PR review ────────┘    │
│                                                     │
└─────────────────────────────────────────────────────┘
```

The orchestrator script (`orchestrator/orchestrator.sh`) manages this loop with configurable cooldown periods, heartbeat tracking via `state.json`, and file-based intervention gates (PAUSE, STOP, NEEDS_INTERVENTION).

---

## Communication and feedback flow

<p align="center">
  <img src="docs/diagrams/communication-flow.png" alt="Communication & Feedback Flow" width="800"/>
</p>

**Claude (Maestro)** sits at the top. It orchestrates the entire workflow — planning, delegating, verifying, and shipping.

**Claude Agents + Codex** execute the actual work. Maestro deploys 5 specialized agents plus Codex as an independent co-worker. Agents write code, run tests, check compliance, and report results back to Maestro.

**GitHub** receives the code. Agents push commits, create PRs, and update issues. GitHub is the system of record for all code changes.

**Gemini + Copilot** review PRs on GitHub. Their feedback flows back to Maestro via the PR review gate in `/session-start`. This creates a multi-model verification loop — Claude writes, Codex cross-checks, Gemini and Copilot review independently.

**iMessage Updates** go to you. Throughout the process, Maestro pushes status updates directly to your phone via osascript. You stay informed without managing micro-tasks. Drop a PAUSE file if you want to intervene; drop STOP to shut it down.

---

## Project lifecycle

<p align="center">
  <img src="docs/diagrams/project-lifecycle.png" alt="Project Lifecycle" width="800"/>
</p>

### Phase 1: Planning and PRD

Start by planning your project with Claude. Break the idea into Pre-MVP, MVP, and Post-MVP scopes. After 3 planning cycles, start a new Claude session — loop this until every ambiguity is resolved, like a waterfall planning process. The output is a finalized, detailed PRD covering all MVP cycles.

### Phase 2: Prototyping and agent army assembly

Create a GitHub repo and upload the PRD and cycle plans. Have Claude build a simple HTML/CSS/JS prototype — this is for you, not Claude. Play with it, edit it, refine it until you're satisfied with the direction.

Once context is established and the PRD is final, instruct Claude to generate a full "Agent Army" mirroring a real engineering org:

PM → PO → Designer → BA → Engineering Manager → Lead Backend → Lead DevOps → Lead Frontend → Lead QE → Selling → Finance → Marketing → Researcher → R&D

Then find and configure the relevant MCPs, plugins, skills (`find-skills`), and rules based on your project's needs.

### Phase 3: Autonomous execution

Create development tickets using a BDD/TDD hybrid approach — milestones, tasks, and project notes. The orchestrator takes over from here, running 24/7 through the session-start → session-implement → session-end loop until the project ships.

---

## Quick start

### 30-second copy

```bash
# Clone MAESTRO
git clone https://github.com/ozzyakben/maestro.git
cd maestro

# Copy .claude/ to your project
cp -r .claude/ /path/to/your-project/.claude/

# Copy orchestrator scripts
cp -r orchestrator/ /path/to/your-project/orchestrator/

# Copy session commands
cp -r commands/ /path/to/your-project/.claude/commands/
```

### Configure for your project

```bash
# 1. Set your project context
vim .claude/memory/project-context.md

# 2. Customize rules for your stack
vim .claude/rules/01-security.md

# 3. Set orchestrator environment
cp .env.example .env
vim .env   # Set MAESTRO_PROJECT_DIR, MAESTRO_IMESSAGE_TO, etc.

# 4. Install (interactive wizard)
./orchestrator/install.sh
```

### Start the orchestrator

```bash
# Launch in tmux
./orchestrator/start.sh start

# Check status
./orchestrator/start.sh status

# Attach to session
./orchestrator/start.sh attach

# View logs
./orchestrator/start.sh logs

# Stop
./orchestrator/start.sh stop
```

### Set up Cowork scheduled tasks

In Claude Desktop → Cowork → Schedule:

| Task            | Interval     | File                        |
| --------------- | ------------ | --------------------------- |
| Gatekeeper      | Every 30 min | `cowork/gatekeeper.md`      |
| Monitor         | Every 30 min | `cowork/monitor.md`         |
| Frontier Evolve | Daily        | `cowork/frontier-evolve.md` |

### Add GitHub PR reviewers

Follow `.github/gemini-copilot-setup.md` to configure Gemini and Copilot as automated reviewers on your repo.

See [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md) for the full 30-minute walkthrough.

---

## Repository structure

```
maestro/
├── .claude/                          # Claude Code configuration root
│   ├── agents/                       # 5 verification agents
│   │   ├── compliance-detector.md    # FERPA/HIPAA/GDPR/SOC2/PCI-DSS
│   │   ├── security-auditor.md       # OWASP Top 10, secrets, CVEs
│   │   ├── release-readiness.md      # Quality gate validation
│   │   ├── research-validator.md     # Three-source verification
│   │   ├── code-simplicity.md        # 20-line functions, 300-line files
│   │   └── README.md
│   ├── rules/                        # 8 engineering rules
│   │   ├── 01-security.md            # Secrets, OWASP, input validation
│   │   ├── 02-clean-code.md          # Simplicity, naming, file limits
│   │   ├── 03-dry.md                 # Don't repeat yourself
│   │   ├── 04-solid.md               # SOLID principles
│   │   ├── 05-git-workflow.md        # Branch strategy, commits
│   │   ├── 06-documentation.md       # ADRs, session logs, specs
│   │   ├── 07-research-before-code.md # Three-source verification
│   │   ├── 08-docs-first.md          # Fetch current library docs first
│   │   └── README.md
│   ├── memory/                       # Persistent context across sessions
│   │   ├── project-context.md        # What you're building
│   │   ├── progress-tracker.md       # Feature status, sprints
│   │   ├── lessons-learned.md        # Bugs, gotchas, patterns
│   │   └── session-log.md            # Work accomplished, next steps
│   ├── sessions/                     # Session audit trail
│   │   └── SESSION_TRACKER.md        # Master index of all sessions
│   ├── skills/                       # Auto-triggering workflows
│   │   └── documentation-first/      # Context7 verification skill
│   ├── codex/                        # Codex co-worker integration
│   │   ├── config.toml               # Codex project config
│   │   └── instructions.md           # Project context for Codex
│   ├── hooks/                        # PreToolUse, PostToolUse, Stop
│   │   └── settings.json
│   └── templates/                    # Starter templates
│       ├── CLAUDE.md.template        # Global Claude config
│       ├── project-CLAUDE.md.template # Project-level config
│       └── .claudeignore.template
├── orchestrator/                     # Autonomous execution engine
│   ├── orchestrator.sh               # Main loop script
│   ├── start.sh                      # tmux launcher (start/stop/attach)
│   ├── install.sh                    # Interactive setup wizard
│   ├── com.maestro.plist             # macOS launchd auto-start
│   └── README.md
├── commands/                         # Session lifecycle commands
│   ├── session-start.md              # Phase 1: Plan
│   ├── session-implement.md          # Phase 2: Execute
│   ├── session-end.md                # Phase 3: Review & Ship
│   └── README.md
├── cowork/                           # Scheduled task definitions
│   ├── gatekeeper.md                 # Health check (every 30 min)
│   ├── monitor.md                    # Auto-restart + iMessage
│   └── frontier-evolve.md            # Daily Claude setup updater
├── .github/
│   ├── workflows/pr-checks.yml      # CI/CD pipeline
│   └── gemini-copilot-setup.md       # PR reviewer configuration
├── docs/
│   ├── GETTING_STARTED.md            # 30-minute setup walkthrough
│   └── diagrams/                     # Architecture diagrams
│       ├── maestro-banner.png
│       ├── system-architecture.png
│       ├── orchestrator-loop.png
│       ├── project-lifecycle.png
│       ├── communication-flow.png
│       ├── production-orchestrator.png
│       ├── production-session.png
│       ├── production-codex.png
│       ├── imessage-orchestrator.png
│       ├── imessage-gatekeeper.png
│       └── imessage-evolution.png
├── templates/                        # Root-level templates
│   ├── CLAUDE.md.template
│   └── .claudeignore.template
├── MANIFEST.md                       # Complete file inventory
├── .env.example                      # Environment variables template
├── .gitignore
├── LICENSE                           # MIT
└── README.md                         # This file
```

**55 files** of configuration, documentation, automation, and production screenshots.

---

## Core components

### Agents

5 agents that run automated quality checks on your code. Each agent is a markdown file defining its role, triggers, and checklist.

| Agent                 | What it checks                                              | When to run                        |
| --------------------- | ----------------------------------------------------------- | ---------------------------------- |
| `compliance-detector` | FERPA, HIPAA, GDPR, SOC2, PCI-DSS violations                | After code touching sensitive data |
| `security-auditor`    | Hardcoded secrets, OWASP Top 10, dependency CVEs            | Before every commit                |
| `release-readiness`   | Tests pass, lint clean, docs updated, quality gates         | Before shipping                    |
| `research-validator`  | Spec verified, reference code checked, library docs fetched | Before implementing features       |
| `code-simplicity`     | Functions >20 lines, files >300 lines, nesting >2 levels    | After writing significant code     |

### Rules

8 rules enforced via hooks and code review. Each rule is a standalone markdown file with examples, checklists, and anti-patterns.

| Rule                      | What it prevents                                               |
| ------------------------- | -------------------------------------------------------------- |
| `01-security`             | Hardcoded secrets, missing input validation, OWASP violations  |
| `02-clean-code`           | Functions >20 lines, files >300 lines, deep nesting, bad names |
| `03-dry`                  | Duplicated logic, scattered config, copy-paste code            |
| `04-solid`                | God classes, tight coupling, interface pollution               |
| `05-git-workflow`         | Direct commits to main, messy history, missing PR reviews      |
| `06-documentation`        | Missing ADRs, stale docs, undocumented decisions               |
| `07-research-before-code` | Building on assumptions, skipping spec verification            |
| `08-docs-first`           | Using stale API signatures, trusting LLM memory over real docs |

### Memory system

4 files that persist context across sessions. Read these at the start of every session.

| File                  | What it tracks                                        | Update frequency                   |
| --------------------- | ----------------------------------------------------- | ---------------------------------- |
| `project-context.md`  | Tech stack, constraints, team, architecture decisions | Once per project, update quarterly |
| `progress-tracker.md` | Feature status, sprint progress, blockers, metrics    | After each session                 |
| `lessons-learned.md`  | Bugs found, gotchas discovered, non-obvious patterns  | As discovered                      |
| `session-log.md`      | What was done, what was learned, what's next          | After each session                 |

### Codex co-worker

Codex (GPT-5.3) runs as an independent co-worker alongside Claude. Same-model bias is real — Claude agents share training biases. Codex catches different classes of bugs and suggests different patterns.

| Session phase        | Codex role       | What it does                                       |
| -------------------- | ---------------- | -------------------------------------------------- |
| `/session-start`     | Pair Planner     | Reviews the implementation plan, flags blind spots |
| `/session-implement` | Pair Implementer | Works in parallel on independent tasks             |
| `/session-end`       | Pair Reviewer    | Independent code review before PR                  |

### Hooks

Three hooks fire automatically during development:

- **PreToolUse (Write/Edit)** — Reminds to verify docs before writing code
- **PostToolUse (Write/Edit)** — Checks for tenant scoping, audit logging, function size
- **Stop** — Captures session memory before context expires

---

## Comparison with alternatives

| Feature                     | MAESTRO          | Devin ($20/mo) | CrewAI          | Cursor       |
| --------------------------- | ---------------- | -------------- | --------------- | ------------ |
| Fully autonomous 24/7 loop  | Yes              | Yes            | No (task-based) | No (copilot) |
| Multi-AI cross-verification | 4 models         | 1 model        | Configurable    | 1 model      |
| Open source                 | MIT              | No             | Yes             | No           |
| Session memory persistence  | Yes (4 files)    | Limited        | No              | No           |
| File-based intervention     | Yes              | Web UI         | No              | No           |
| Compliance agents           | 5 specialized    | No             | No              | No           |
| iMessage notifications      | Yes              | Slack/email    | No              | No           |
| macOS launchd auto-start    | Yes              | Cloud-hosted   | No              | No           |
| GitHub PR review gate       | Gemini + Copilot | Internal       | No              | No           |
| Cost                        | API costs only   | $20/mo + API   | API costs       | $20/mo + API |

---

## Customization

MAESTRO is a template — fork it and make it yours.

**Swap the compliance framework:** Edit `agents/compliance-detector.md` to check GDPR instead of FERPA, or SOC2 instead of HIPAA.

**Change the AI models:** Replace Codex with another model in `codex/config.toml`. Add or remove GitHub PR reviewers in `.github/gemini-copilot-setup.md`.

**Adjust quality thresholds:** Edit `rules/02-clean-code.md` to allow 25-line functions instead of 20. Change file size limits in `rules/02-clean-code.md`.

**Add domain-specific rules:** Create `rules/09-your-domain.md` following the existing pattern.

**Add custom skills:** Create skills in `.claude/skills/` that auto-trigger on file patterns.

**Change notification method:** Replace the iMessage osascript calls in `orchestrator.sh` with Slack webhooks, email, or Discord.

**Adjust orchestrator timing:** Edit `COOL_DOWN_SECONDS`, `CODE_REVIEW_WAIT`, and `MAX_CYCLES` in `orchestrator.sh` or `.env`.

---

## Environment variables

Copy `.env.example` and configure:

```bash
MAESTRO_PROJECT_DIR="/path/to/your/project"
MAESTRO_IMESSAGE_TO="+1234567890"
MAESTRO_COOL_DOWN=300          # Seconds between cycles
MAESTRO_CODE_REVIEW_WAIT=600   # Seconds to wait for PR reviews
MAESTRO_MAX_CYCLES=0           # 0 = infinite
MAESTRO_LOG_DIR="./logs"
MAESTRO_STATE_FILE="./state.json"
```

---

## File-based intervention

Control the orchestrator without killing the process:

| File                 | Effect                                                                   |
| -------------------- | ------------------------------------------------------------------------ |
| `PAUSE`              | Pauses after current phase completes. Remove to resume.                  |
| `STOP`               | Graceful shutdown after current phase.                                   |
| `NEEDS_INTERVENTION` | Created by orchestrator when it hits an unrecoverable error. Check logs. |

```bash
# Pause the orchestrator
touch /path/to/project/PAUSE

# Resume
rm /path/to/project/PAUSE

# Stop gracefully
touch /path/to/project/STOP
```

---

## How the Gatekeeper and Monitor work

**Gatekeeper** (Cowork scheduled task, every 30 min): Reads `state.json`, checks the last heartbeat timestamp, verifies the tmux session exists, confirms the orchestrator process is running. If anything looks wrong, it creates a `NEEDS_INTERVENTION` file and sends an iMessage alert.

**Monitor** (Cowork scheduled task, every 30 min): If the orchestrator is down and no `STOP` file exists, the Monitor restarts it automatically. It also sends periodic iMessage summaries of completed cycles, current phase, and any errors.

**Frontier Evolve** (Cowork scheduled task, daily): Scans Anthropic's docs, changelogs, and GitHub repos for Claude Code updates. Applies discovered changes to your CLAUDE.md, settings, and MCP configuration. Keeps your setup at the cutting edge.

---

## License

MIT — use freely, modify freely, attribute [Ozzy Akben](https://omerakben.com/).

---

## Contributing

If you improve MAESTRO, open a PR. Particularly welcome:

- New verification agents for specific domains
- Rules for additional tech stacks (Rust, Go, Java)
- Alternative notification integrations (Slack, Discord, email)
- Windows/Linux orchestrator scripts
- Additional Cowork scheduled task templates

---

<p align="center">
  <strong>Built by <a href="https://omerakben.com/">Ozzy Akben</a></strong> · <a href="https://www.linkedin.com/company/tuelai">LinkedIn</a><br/>
  Extracted from the production orchestrator behind <a href="https://tuel.ai/">TUEL AI</a>
</p>
