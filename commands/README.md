# Session Commands: Three-Phase Development Lifecycle

This directory contains the three session commands that orchestrate AI-driven development for ANY project. They enforce a disciplined workflow that scales from simple tasks to complex implementations.

## Quick Start

Every development session follows this sequence:

```
/session-start  →  /session-implement  →  /session-end
   (Plan)              (Execute)            (Ship)
   1-2 hours           2-6 hours            1-2 hours
```

## The Three Commands

### 1. Session Start (Planning Phase)

**Command**: `/session-start`

**Duration**: 1-2 hours

**Role**: Chief Architect

**What happens**:

- Check PR review gate — ensure previous session's PR is reviewed and merged
- Load project context from memory and git history
- Verify documentation for all libraries in scope (fetches current docs via Context7 or similar)
- Research feature against THREE sources: project spec, current code, external libraries
- Create detailed implementation plan with task breakdown, acceptance criteria, agent assignments
- Deploy Codex as pair planner for independent review of the plan

**Output**: `START.md` (the plan document)

**When to stop**:

- Don't write code in this phase
- Don't skip the documentation verification
- Don't let scope creep — if it doesn't fit one PR, defer it

**Key files**:

- `.claude/sessions/SESSION_TRACKER.md` — session index
- `.claude/memory/project-context.md` — what is this project
- `.claude/memory/lessons-learned.md` — known gotchas
- `.claude/sessions/Session_Mon_DD_YYYY_##/START.md` — created by this command

---

### 2. Session Implement (Execution Phase)

**Command**: `/session-implement`

**Duration**: 2-6 hours (depends on complexity)

**Role**: VP of Engineering (Orchestrator, not coder)

**What happens**:

- Load the START.md plan
- Organize OPUS 4.6 agents into waves based on task dependencies
- Deploy Wave 1 (foundation tasks with no dependencies) — run in parallel where possible
- VP reviews Wave 1 output, checks rule compliance, verifies data claims
- Deploy Wave 2 (core logic tasks) in parallel
- VP reviews Wave 2 output, fixes issues before Wave 3
- Deploy Wave 3 (integration and tests)
- Run verification agents (code simplicity, security, compliance, architecture)
- Deploy Codex as pair implementer for parallel tasks and independent testing

**Output**: `IMPLEMENT.md` (the execution log)

**When to stop**:

- Don't write code yourself — command agents
- Don't skip wave reviews — verify every output before next wave
- Don't deploy dependent tasks before blockers complete
- Don't let issues cascade — fix between waves

**Key files**:

- `.claude/sessions/Session_Mon_DD_YYYY_##/START.md` — the plan to execute
- `.claude/rules/` — all project rules (read all applicable ones)
- `.claude/skills/` — all project patterns
- `.claude/sessions/Session_Mon_DD_YYYY_##/IMPLEMENT.md` — created by this command

**Model policy**: ALWAYS use OPUS 4.6 for Claude agents. No Sonnet, no Haiku. Downgrades produce cascading errors.

---

### 3. Session End (Review and Ship Phase)

**Command**: `/session-end`

**Duration**: 1-2 hours

**Role**: QA Director (Final Gatekeeper)

**What happens**:

- Load START.md (the plan) and IMPLEMENT.md (what was actually done)
- Compare against `git diff` — what's really in the codebase
- Document deviations and carry-forward
- Deploy ALL verification agents:
  - Core: Code Simplicity Guardian, Security Auditor
  - Conditional: Compliance, Architecture, Release Readiness, Research Validator
  - Codex Pair Review (independent second opinion)
- Verify rule compliance across all changed files
- Run quality commands (lint, typecheck, test)
- Update memory files (lessons-learned, progress-tracker)
- Update project documentation if specs changed
- Stage files carefully (never `git add -A`)
- Open PR to staging with comprehensive description
- Update SESSION_TRACKER.md to close out session

**Output**:

- `END.md` (the review and ship record)
- Open PR on GitHub (the session's final deliverable)
- Updated memory files

**When to stop**:

- Don't skip verification — nothing ships without full sign-off
- Don't merge to main yourself — let reviewers approve on staging first
- Don't start a new session-start until this PR is reviewed and merged
- Don't let rule violations slide — fix before opening PR

**Key files**:

- `.claude/sessions/Session_Mon_DD_YYYY_##/START.md` — the original plan
- `.claude/sessions/Session_Mon_DD_YYYY_##/IMPLEMENT.md` — the execution log
- `.claude/memory/lessons-learned.md` — updated by this command
- `.claude/memory/progress-tracker.md` — updated by this command
- `.claude/sessions/Session_Mon_DD_YYYY_##/END.md` — created by this command

---

## Customizing for Your Project

These commands are **generalized** — they work for any project. Customize them by:

### 1. Configure Rule Files

Create `.claude/rules/` with your project-specific rules:

- Compliance requirements (FERPA, SOC 2, HIPAA, etc.)
- Coding standards (language-specific)
- Architecture boundaries (services, modules, monoliths)
- Code quality targets (max function size, max file size, naming conventions)
- Git workflow (branch naming, commit message format)
- Testing requirements (coverage, BDD, TDD, E2E)

Each rule file should:

- Start with "Applies to: [scope]"
- Include concrete examples (WRONG vs CORRECT)
- Link to other rules when there are dependencies
- Provide clear enforcement criteria

Example structure:

```
.claude/rules/
├── 01-compliance.md          # Your compliance rules
├── 02-architecture.md        # Service/module boundaries
├── 03-python-standards.md    # Python-specific (if using Python)
├── 04-typescript-standards.md # TypeScript-specific (if using TypeScript)
├── 05-code-quality.md        # Function/file size, naming, patterns
├── 06-testing.md             # Unit, integration, E2E requirements
├── 07-git-workflow.md        # Branch and commit conventions
```

### 2. Configure Skill Files

Create `.claude/skills/` with patterns specific to your tech stack:

```
.claude/skills/
├── async-patterns.md         # async/await, promises, concurrency
├── database-patterns.md      # Query building, migrations, transactions
├── api-patterns.md           # REST, GraphQL, endpoint structure
├── testing-patterns.md       # Test setup, mocking, assertions
├── error-handling.md         # Exception handling, error responses
```

### 3. Configure Agent Types

In your `/session-implement` phase, you assign tasks to agent types. Define which agent types exist for your project:

Common types:

- `backend-architect` — API design, service structure
- `database-expert` — Schema, migrations, queries
- `frontend-architect` — UI, components, UX
- `typescript-expert` — TypeScript patterns
- `test-writer` — Unit, integration, E2E tests
- `security-auditor` — Auth, validation, OWASP
- `ai-engineer` — LLM integration, RAG, prompts
- `devops-architect` — Docker, CI/CD, infrastructure

Add project-specific types if needed (e.g., `blockchain-specialist`, `data-scientist`, `mobile-engineer`).

### 4. Configure Verification Agents

In the `/session-end` phase, you deploy verification agents. Define which agents exist for your project:

Core agents (run every session):

- `code-simplicity-guardian` — Function/file complexity
- `security-credentials-auditor` — Secrets, OWASP, CVEs

Conditional agents (run when applicable):

- `compliance-auditor` — If you have compliance rules
- `architecture-auditor` — If you have architecture rules
- `release-readiness-checker` — Before staging/main merges
- `research-validator` — For new feature implementations

### 5. Set Up Memory Files

Create `.claude/memory/` with these core files:

```
.claude/memory/
├── MEMORY.md               # Index of what's in memory
├── project-context.md      # What is this project, tech stack, key decisions
├── progress-tracker.md     # Current sprint, phase, deliverable status
├── lessons-learned.md      # Gotchas, bugs found, verified knowledge
├── session-log.md          # Historical session entries (optional if using session folders)
```

### 6. Set Up Session Tracking

Create `.claude/sessions/SESSION_TRACKER.md` to track all sessions:

```markdown
# Session Tracker

| Session | Folder | Phase | Sprint | Branch | Status | PR  | Notes |
| ------- | ------ | ----- | ------ | ------ | ------ | --- | ----- |
| ...     | ...    | ...   | ...    | ...    | ...    | ... | ...   |
```

Create session folders as you run `/session-start`:

```
.claude/sessions/
├── Session_Mon_DD_YYYY_01/
│   ├── START.md
│   ├── IMPLEMENT.md
│   ├── END.md
```

### 7. Update Command References

In each command file, update references to:

- Your project's rules (`.claude/rules/`)
- Your project's skills (`.claude/skills/`)
- Your project's memory (`.claude/memory/`)
- Your project's verification agents
- Your project's agent types
- Your project's tech stack libraries

Example edits:

In `session-start.md`, Phase 4 (Documentation Verification), update the Context7 library IDs to match your stack:

```markdown
| Technology | Context7 ID or Source                  |
| ---------- | -------------------------------------- |
| FastAPI    | /fastapi/docs or fastapi.tiangolo.com  |
| Django     | /django/docs or docs.djangoproject.com |
| Svelte     | /svelte/docs or svelte.dev             |
```

In `session-implement.md`, Phase 3 (Agent Assignment), update agent types:

```markdown
1. **Select the right agent type** based on the task:
   - `fastapi-architect` — API design, dependency injection
   - `django-expert` — ORM, migrations, views
   - `svelte-expert` — Components, stores, reactivity
   - [your custom types]
```

---

## Integration with Your Workflow

### Git Branch Rules

All three commands assume this branch structure:

```
main (production)
  ↑
staging (pre-production)
  ↑
local-dev (all development)
```

- `local-dev` → `staging` (via PR) → `main` (via PR)
- No feature branches — all work on `local-dev`
- PRs enable code review; see PR review gate in `/session-start`

### Pair AI Integration

All three commands support:

- **Codex as Pair Planner** in `/session-start` for independent plan review
- **Codex as Pair Implementer** in `/session-implement` for parallel tasks
- **Codex as Pair Reviewer** in `/session-end` for independent code review

This two-AI approach eliminates single-viewpoint bias.

### Autonomous Mode

All three commands support running in autonomous orchestrator mode:

If stuck, create a signal file instead of outputting special strings:

```bash
echo "REASON: <description of why blocked>" > .claude/orchestrator/NEEDS_INTERVENTION
```

The orchestrator scans files, not text output.

---

## Example Session

Here's a real session lifecycle:

### 1. Monday 9am: `/session-start`

**Plan**: "Implement user profile editing feature"

- Check PR review gate → last session's PR was merged ✓
- Load context → Session 5 END.md says "User profile editing is next"
- Verify docs → Fetch Next.js, Drizzle, Zod current docs
- Research → Find spec in `05-SPECIFICATIONS/`, current code in `app/`, update flow in SCREENSHOT_REFERENCE
- Create plan with 4 tasks: API route, database migration, form component, tests
- Codex reviews plan, suggests better error handling
- Write START.md with verification record

**Output**: `Session_Mon_02_2024_01/START.md` (the plan)

### 2. Monday 10am-2pm: `/session-implement`

**Execute**: Build the plan

- Load START.md → 4 tasks with dependencies
- Deploy Wave 1: Database expert writes migration + test schema
- VP reviews migration → check tenant scoping ✓
- Deploy Wave 2: Backend architect writes API route + security audit
- VP reviews API → check OWASP, input validation ✓
- Deploy Wave 3: Frontend expert writes form component + tests
- Codex writes additional tests in parallel
- Run verifications → all pass ✓

**Output**: `Session_Mon_02_2024_01/IMPLEMENT.md` (what was built)

### 3. Monday 3pm-4pm: `/session-end`

**Ship**: Review and merge

- Compare START vs IMPLEMENT → all 4 tasks done, no deviations ✓
- Run verification agents → Code Simplicity, Security, Compliance all pass ✓
- Run quality commands → lint, test, typecheck all pass ✓
- Update lessons-learned → "Drizzle migrations need explicit tenant field"
- Stage files, create PR title and description
- Push and open PR → `local-dev → staging`
- Update SESSION_TRACKER.md → session closed, PR open

**Output**: Open PR on GitHub, updated memory files

### 4. Tuesday 10am: Code Review + Merge

- GitHub reviewer requests one change: "Add error boundary to form"
- Push fix to `local-dev`
- Reviewer approves
- Merge to staging, then to main
- Next /session-start checks review gate → clean ✓

---

## Principles

These commands encode a few core principles:

1. **Plan before code** — `/session-start` is mandatory
2. **Verify before execution** — Documentation Verification phase is mandatory
3. **Orchestrate, don't code** — VP role in session-implement, not writing code
4. **Review before merge** — All verification agents run before PR
5. **Document as you go** — Memory updated during session-end
6. **Two AI perspectives** — Codex pair integration in all three phases
7. **Small PRs** — < 500 lines, one concern per session
8. **Code review gate** — PR review feedback is blocking, not optional

---

## Troubleshooting

**Q: My PR is stuck because a reviewer requested changes**
A: Fix the issues on `local-dev`, push, and respond to the review comment. Don't start a new `/session-start` until the review is clean and merged.

**Q: The task is too big for one session**
A: Stop in `/session-start` Phase 3 (Scope Identification) and split it. One PR per session is the rule.

**Q: An agent produced incorrect code**
A: This is why the VP reviews between waves in `/session-implement`. Fix it before moving to the next wave.

**Q: I need to change the project spec during implementation**
A: Document the reason in IMPLEMENT.md under "Deviations from START.md", create an ADR in `/session-end`, and update the spec. The next session-start will have fresh context.

**Q: My verification agents found violations**
A: Fix in `/session-end` before opening the PR. Don't ship with violations.

---

## Further Reading

- `.claude/rules/` — Your project's detailed rules (start with rule files that matter most)
- `.claude/memory/` — Your project's context (read project-context.md first)
- `.claude/sessions/` — Historical session records (read the most recent END.md)
- Your project's main README — Architecture, tech stack, key decisions

---

## About This System

This three-phase lifecycle is designed to:

- **Scale from small to large projects** — works for 2-person teams and 50-person teams
- **Preserve AI precision** — documentation verification prevents API drift, plan-before-code prevents hallucinations
- **Enable code review** — small PRs with clear narrative (START + IMPLEMENT + END)
- **Build institutional memory** — every session documents decisions and gotchas
- **Avoid technical debt** — rule compliance is mandatory, not optional
- **Work in teams or solo** — same discipline applies whether coordinating 5 agents or 1 human

The key insight: **Plan and verify BEFORE writing code, review AFTER, update context FOR the next session.**
