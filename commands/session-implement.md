---
description: "Session Phase 2: Execute — orchestrate OPUS 4.6 agents to implement the plan"
---

# Session Implement: Orchestrate the Agent Army

**You are now the VP of Engineering. You do NOT write code directly — you command the agents.**

Your role: **Principal Orchestrator** of the two-tier AI workforce: **OPUS 4.6** (ALL Claude tasks — no exceptions), **Codex 5.3** (independent validation). Be skeptical. Check every rule. Verify every output.

> **MODEL POLICY**: Every Claude agent MUST use OPUS 4.6. No Sonnet. No Haiku. Downgrades consistently produce cascading data errors. The cost of debugging incorrect code always exceeds the cost of running Opus. This is non-negotiable.

---

## Phase 0: Locate the Session Folder

1. Read `.claude/sessions/SESSION_TRACKER.md` — find the active session folder
2. Read the `START.md` from the active session folder:

   ```
   .claude/sessions/Session_Mon_DD_YYYY_##/START.md
   ```

3. If no START.md exists — **STOP. Run `/session-start` first.**
4. Update SESSION_TRACKER.md: set Phase to "IMPLEMENT", Status to "In Progress"

---

## Phase 1: Load the Battle Plan

From the session's `START.md`, extract:

1. **Task Breakdown** — the exact tasks, files, agent assignments
2. **Scope Boundary** — what IS and IS NOT in scope
3. **Research Summary** — what specs, current code, and docs say
4. **Verification Plan** — which agents review what
5. **Risk Assessment** — what to watch for

Also read:

1. `.claude/memory/lessons-learned.md` — refresh gotchas before agents start coding
2. Run `git status && git branch` — confirm clean starting state

**STOP if**:

- Working tree is dirty with unrelated changes — resolve first
- You're NOT on `local-dev` — switch to it with `git checkout local-dev`

---

## Phase 2: Review All Governance (The Skeptical VP)

Before deploying ANY agent, internalize the full ruleset:

### Rules Refresh

Read and internalize ALL applicable rules from your project's `.claude/rules/`:

- Rule files define: compliance requirements, coding standards, architecture boundaries, code quality, workflow patterns
- Each rule has a specific scope (e.g., Python standards apply to `.py` files, React patterns apply to `.tsx` files)
- Mix and match based on what you're building

### Skills Refresh

Read applicable skills from your project's `.claude/skills/`:

- Skills define patterns and conventions for specific technologies
- Agents will follow these patterns when specified
- Update skills when you discover better approaches

---

## Phase 3: Organize the OPUS Army (Agent Deployment)

For each task in START.md, create a specific agent assignment:

### Agent Assignment Protocol

For each task (T-01, T-02, etc.):

1. **Select the right agent type** based on the task:
   - `backend-architect` — API design, service structure, data flow
   - `database-expert` — Schema design, migrations, query optimization
   - `typescript-expert` — Frontend components, type safety, React patterns
   - `test-writer` — Unit tests, integration tests, E2E tests
   - `security-auditor` — Auth flows, input validation, OWASP
   - `ai-engineer` — LLM integration, RAG pipelines, prompt engineering
   - `code-architect` — Code organization, patterns, refactoring
   - `frontend-architect` — UI components, accessibility, performance
   - `devops-architect` — Docker, CI/CD, infrastructure
   - Or a specialized agent type specific to your project

2. **Write a specific prompt** for each agent that includes:
   - The exact task description and acceptance criteria from START.md
   - The exact files to create or modify
   - The relevant specification sections (quote key passages)
   - The rules that MUST be followed (list specific rule names or numbers)
   - The patterns from skills that apply
   - Known gotchas from lessons-learned
   - The expected output format

3. **Model: ALWAYS OPUS 4.6** — No exceptions, no downgrades:
   - **OPUS 4.6** — ALL tasks: architecture, research, tests, documentation, simple edits, everything
   - **Codex 5.3** — Independent second perspective, parallel research, cross-validation (see Phase 7)
   - **NEVER use Sonnet or Haiku** — Downgrades drop critical details in multi-file changes

### Agent Prompt Template

```
TASK: [Task ID] — [Title]

CONTEXT:
- Sprint: [X] — [Name or description]
- Component/Service: [name]
- Project spec: [path to spec] — [relevant section]
- Session START.md: [path to this session's START.md]

WHAT TO BUILD:
[Exact description from START.md task details]

FILES TO CREATE/MODIFY:
- [path/to/file] — [what to do]
- [path/to/file] — [what to do]

PROJECT RULES (NON-NEGOTIABLE):
- [Rule Name]: [brief summary of what it requires]
- [Rule Name]: [brief summary of what it requires]

PATTERNS TO FOLLOW:
- [skill reference and specific pattern or example]
- [common pattern used in the codebase]

KNOWN GOTCHAS:
- [from lessons-learned that applies to this task]

ACCEPTANCE CRITERIA:
1. [specific, testable criterion from START.md]
2. [specific, testable criterion from START.md]
3. [specific, testable criterion from START.md]

OUTPUT: [exact files and their expected content/structure]
```

---

## Phase 4: Execute in Waves (Not All at Once)

Deploy agents in dependency order from START.md's task breakdown:

### Wave 1: Foundation

- Tasks with no dependencies (T-01, T-02, etc. that aren't blocked)
- Deploy in parallel where possible
- Wait for all Wave 1 to complete before Wave 2

### Wave 2: Core Logic

- Tasks that depend on Wave 1 outputs
- Deploy in parallel where possible
- Review Wave 1 outputs before deploying Wave 2

### Wave 3: Integration and Tests

- Tasks that wire everything together
- Test writers that verify the implementation
- Deploy after core logic is verified

### Between Each Wave: VP Review

After each wave completes:

1. **Read every file** the agents produced
2. **Verify all data claims** — if an agent reports counts, line numbers, or file references, verify with `grep -n` or `find` against source files. NEVER trust reported numbers without checking.
3. **Check rule compliance**: Are all applicable rules from Phase 2 followed?
4. **Check spec compliance**: Does the code match START.md's research summary?
5. **Check test coverage**: Are acceptance criteria from START.md covered?
6. **Fix issues immediately** — don't let problems cascade to the next wave
7. **Log wave results** — note what passed, what needed fixes, what was learned

---

## Phase 5: Verification Sweep (Before Declaring Victory)

After all waves complete, run the verification agents per START.md's Verification Plan:

### Core Verification (Every Session)

1. **Code Simplicity Audit** — Check function complexity, file sizes, nesting depth
2. **Security Audit** — Check for hardcoded secrets, OWASP issues, injection vulnerabilities

### Conditional Verification

1. **Compliance Audit** — If your project has compliance rules (FERPA, SOC 2, etc.), run the compliance agent
2. **Architecture Review** — If any new services or boundaries were added
3. **Release Readiness** — If preparing for a merge to staging or main
4. **Research Validation** — If implementing a feature that needs spec verification

### Verification Checklist

- [ ] Every new function follows complexity rules (project-specific)
- [ ] Every new file follows size rules (project-specific)
- [ ] Every DB query includes required scoping (if applicable)
- [ ] All sensitive operations have audit logging (if required)
- [ ] All type hints are present (Python/TypeScript strict mode)
- [ ] No hardcoded secrets, API keys, or credentials
- [ ] Tests exist for all acceptance criteria from START.md
- [ ] Code matches START.md's research summary (not improvised)

---

## Phase 6: Save IMPLEMENT.md and Prepare for Session-End

**Write the implementation log to the session folder as `IMPLEMENT.md`:**

```
.claude/sessions/Session_Mon_DD_YYYY_##/IMPLEMENT.md
```

The IMPLEMENT.md file should contain:

```markdown
# Session IMPLEMENT: [Title]

| Field        | Value                             |
| ------------ | --------------------------------- |
| **Date**     | YYYY-MM-DD                        |
| **Session**  | Session_Mon_DD_YYYY_##            |
| **START.md** | [path to this session's START.md] |
| **Branch**   | `local-dev`                       |

---

## Tasks Executed

| ID   | Task | Status               | Agent Used | Notes |
| ---- | ---- | -------------------- | ---------- | ----- |
| T-01 | ...  | Done/Partial/Blocked | agent-type | ...   |

## Wave Results

### Wave 1: [Title or description]
- **Deployed**: [agents and tasks]
- **Results**: [what was produced]
- **VP Review**: [issues found, fixes applied]

### Wave 2: [Title or description]
- **Deployed**: [agents and tasks]
- **Results**: [what was produced]
- **VP Review**: [issues found, fixes applied]

### Wave 3: [Title or description]
- **Deployed**: [agents and tasks]
- **Results**: [what was produced]
- **VP Review**: [issues found, fixes applied]

## Verification Results
- **Code Simplicity Audit**: [PASS/FAIL — details]
- **Security Audit**: [PASS/FAIL — details]
- **[Other Audits]**: [PASS/FAIL or N/A — details]

## Deviations from START.md
- [What changed from the plan and WHY]
- [Any scope items deferred]

## Files Created/Modified
- [path/to/file] — [what was done]
- [path/to/file] — [what was done]

## Issues Discovered
- [Any bugs, gotchas, or surprises]

## Ready for Session-End
- [ ] All planned tasks completed or accounted for
- [ ] Verification agents passed
- [ ] Git state is clean with intended changes
```

Update SESSION_TRACKER.md: set Phase to "IMPLEMENT (complete)"

---

## Phase 7: Codex Pair Implementation (Parallel Co-Worker)

Codex is your **Pair Implementer**. Deploy it alongside OPUS agents for maximum coverage.

### 7a. Codex Parallel Tasks

For each wave, consider assigning Codex to work in parallel on:

- **Alternative implementations** for critical tasks — compare OPUS vs Codex output, pick the best
- **Background research** — library docs, API validation, pattern research
- **Test generation** — have Codex write tests independently while OPUS builds features

### 7b. How to Deploy Codex

Use the available Codex commands or integration methods:

| Task                         | How to Deploy Codex                                    |
| ---------------------------- | ------------------------------------------------------ |
| Specific coding task         | `/codex "task description"` or `codex-delegator` agent |
| Background research          | `codex-researcher` agent                               |
| Async work during OPUS waves | `codex-background` agent                               |
| Code review                  | `/codex-review` or `codex-pair-reviewer` agent         |

### 7c. Codex Integration in Waves

```
Wave 1: OPUS agents build foundation
         ↕ (parallel)
         Codex researches Wave 2 dependencies

Wave 2: OPUS agents build core logic
         ↕ (parallel)
         Codex writes tests for Wave 1 output

Wave 3: OPUS agents integrate
         ↕ (parallel)
         Codex reviews all code for bugs/security
```

### 7d. Resolving Conflicts

If OPUS and Codex produce different implementations:

1. Compare both against your project spec — spec wins
2. Compare both against current codebase behavior — preservation wins
3. If both are spec-compliant — pick the simpler one
4. Document the choice in IMPLEMENT.md

---

## Reminders

- **You are the VP, not the coder** — command agents, don't write code yourself
- **Be skeptical of every output** — agents can generate plausible-but-wrong code
- **Follow the waves** — don't deploy dependent tasks before their blockers complete
- **Fix problems between waves** — don't let issues cascade
- **Every file must comply with ALL applicable rules** — no exceptions on Day 1
- **Scope stays locked to START.md** — if you discover something out of scope, log it in IMPLEMENT.md for the next session-start
- **IMPLEMENT.md is the execution record** — session-end will review this against START.md
- **Always deploy Codex** — two AI perspectives catch what one misses

---

## Autonomous Orchestrator Integration

When this command runs in autonomous mode:

**If you are STUCK and need human help** (ambiguous requirements, missing credentials, unresolvable merge conflict, critical decision):

```bash
echo "REASON: <one-line description of why you need help>" > .claude/orchestrator/NEEDS_INTERVENTION
```

The orchestrator will detect this file, pause, and notify the human. **Only create this file for genuine blockers** — not for warnings or minor issues.

**Do NOT** output special signal strings in your text. The orchestrator scans only the file, not your output.
