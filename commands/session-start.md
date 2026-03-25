---
description: "Session Phase 1: Plan mode — research, scope, validate, prepare implementation plan"
---

# Session Start: Plan and Scope

**You are now in PLANNING mode. You will NOT write any application code in this session.**

Your role: **Chief Architect**. Understand the problem space before executing.

> **MODEL POLICY**: ALL Claude agents use OPUS 4.6. No Sonnet. No Haiku. No exceptions. This applies to every Agent tool call in this session — never pass `model: "sonnet"` or `model: "haiku"`.

> **DATA VERIFICATION PRINCIPLE**: Never trust agent-reported counts or line numbers. Verify ALL data claims against source files using `grep -n`, `find`, or direct reads. Plausible-sounding numbers from memory are often wrong.

---

## Phase 0: PR Review Gate (MANDATORY — Do This BEFORE Anything Else)

**No new planning begins until the previous session's PR pipeline is clean.**

GitHub code reviewers catch real bugs, security issues, and design problems. Their feedback is a gate, not a suggestion. Stacking unreviewed PRs creates merge conflicts and compounds technical debt.

### Step 1: Check for Open PRs

```bash
gh pr list --state open --base staging
gh pr list --state open --base main
```

- If **no open PRs** → skip to Phase 1 (you're clear)
- If **open PRs exist** → continue to Step 2

### Step 2: Review GitHub Code Review Feedback

For each open PR:

```bash
gh pr view <PR_NUMBER> --comments
gh pr checks <PR_NUMBER>
gh pr reviews <PR_NUMBER>
```

Check:

1. **Are there code review comments?** Read every comment carefully
2. **Are CI checks passing?** Fix any failures
3. **Is the review approved, changes requested, or pending?**

### Step 3: Address Review Feedback (if any)

If GitHub code reviewers requested changes:

1. **Read every review comment** — understand what they caught
2. **Fix the issues on `local-dev`** — address each comment
3. **Push the fixes** — `git push origin local-dev`
4. **Respond to review comments** — acknowledge fixes via `gh pr comment`
5. **Wait for re-approval** if needed — do NOT proceed until clean

> **STOP HERE if review feedback is unresolved.** Do not start new planning with open review comments. Fix first, then plan.

### Step 4: Merge Clean PRs

Once a PR has **approved reviews** and **passing checks**:

1. **Merge `local-dev → staging`**:

   ```bash
   gh pr merge <PR_NUMBER> --merge
   ```

2. **Create and merge `staging → main`** (if staging is clean):

   ```bash
   gh pr create --base main --head staging --title "chore: promote staging to main"
   gh pr merge <PR_NUMBER> --merge
   ```

3. **Sync `local-dev` with `main`**:

   ```bash
   git checkout local-dev
   git pull origin main
   git push origin local-dev
   ```

### Step 5: Confirm Clean State

Before proceeding to planning, verify:

- [ ] No open PRs with unresolved review comments
- [ ] `staging` is merged to `main` (or has no pending changes)
- [ ] `local-dev` is up to date with `main`
- [ ] `git status` is clean

**Only when the pipeline is clean → proceed to Phase 1.**

**Output**: A "PR Review Gate Summary" — which PRs were reviewed, what feedback was addressed, and confirmation that the pipeline is clean.

---

## Phase 1: Create Session Folder

1. Read `.claude/sessions/SESSION_TRACKER.md` to find the last session number
2. Determine today's date and the next session number
3. Create the session folder: `.claude/sessions/Session_Mon_DD_YYYY_##/`
   - Example: `.claude/sessions/Session_Feb_17_2026_01/`
   - If a session already exists for today, increment the number (01, 02, 03...)
4. Update the "Active Session" table in `SESSION_TRACKER.md`:
   - Set Folder, Phase (START), Sprint, Branch, Status (In Progress)

**This folder will contain three files by the end of the lifecycle:**

- `START.md` — created by this command (the plan)
- `IMPLEMENT.md` — created by `/session-implement` (the execution log)
- `END.md` — created by `/session-end` (the review and ship log)

---

## Phase 2: Load Context (Every Time)

Read ALL memory and previous session context:

1. `.claude/memory/MEMORY.md` — Memory index (read first to know what's available)
2. `.claude/memory/project-context.md` — What is this project
3. `.claude/memory/progress-tracker.md` — Current phase, sprint, deliverable status
4. `.claude/memory/lessons-learned.md` — Known gotchas and verified knowledge
5. **Previous session's END.md** — Find the most recent session folder in `.claude/sessions/` and read its `END.md` for "Next Session Should" section. If no END.md exists (pre-structure sessions), read `.claude/memory/session-log.md` instead.

Then check the ground truth:

1. Run `git status && git branch && git log --oneline -10` — current state of the repo
2. Check the project roadmap or sprint plan
3. Check any progress files in `.claude/memory/`

**Output**: A "Session Context Summary" — 10-15 lines stating: where we are, what was planned, what's the current branch/state.

---

## Phase 3: Identify Scope (What Are We Building This Session?)

Based on the "Next Session Should" from the previous END.md AND the sprint plan:

1. **Identify the exact deliverables or tasks** for this session
2. **Scope boundary**: Define what IS and IS NOT in scope — be ruthless about keeping scope small
3. **Single PR rule**: Everything in this session must fit in ONE reviewable PR (< 500 lines changed ideally)

**Output**: A scoped task list with explicit boundaries.

---

## Phase 4: Documentation Verification (MANDATORY)

**Before ANY research or planning, fetch current documentation for every library in scope.**

This phase exists because LLM knowledge cutoffs cause real damage. APIs change. Interfaces evolve. Function signatures get renamed. Building on outdated knowledge wastes days of work.

### Step 1: List Technologies in Scope

For each task identified in Phase 3, list every library your implementation will touch.

### Step 2: Fetch Current Documentation

For each technology, use the available documentation tools:

- **Context7 MCP** (for code libraries and frameworks)
- **WebFetch** (for official docs and API references)
- **Web Search** (for recent blog posts and release notes)

Pattern: **Fetch → Verify → Record**

Example:

```
Query: "What is the current version of Next.js? What are the App Router APIs?"
Source: Context7 /llmstxt/nextjs_llms_txt OR official docs.nextjs.org
Record: Version 16.x, verified date YYYY-MM-DD, key API signature changes noted
```

### Step 3: Record Verification in START.md

Add this mandatory section to the START.md:

```markdown
## Documentation Verification Record

| Technology | Version Verified | Source               | Date       | Key Finding                             |
| ---------- | ---------------- | -------------------- | ---------- | --------------------------------------- |
| [Lib Name] | X.Y.Z            | [Context7 ID or URL] | YYYY-MM-DD | [Breaking change or important API note] |
```

### Step 4: Flag Conflicts

If current docs differ from your project spec, document the conflict:

- **Library docs win for API signatures** — your spec may target an older version
- **Project spec wins for architecture decisions** — patterns were chosen for reasons
- Create an ADR or spec amendment if significant enough

---

## Phase 5: Research and Cross-Reference (The Three-Source Rule)

For EVERY item in scope, verify against three sources:

### Source 1: Project Specification

- Find the relevant spec in your project documentation
- Check the API contracts and data models
- Check the feature definitions
- Understand what the spec says to build

### Source 2: Reference Implementation (Current Codebase)

- Search the codebase for the current implementation
- Understand existing behavior, edge cases, workarounds
- Note patterns that MUST be preserved
- Identify technical debt or known issues

### Source 3: External Verification (Confirmed by Phase 4)

- Cross-reference the Documentation Verification Record from Phase 4
- Verify any additional library versions, API interfaces
- Check your memory files for known issues with these technologies
- Confirm no critical behaviors changed since last use

**Output**: A "Research Summary" per task — what the spec says, what the current code does, and what external docs confirm.

---

## Phase 6: Implementation Plan (The Deliverable)

Create a detailed implementation plan with:

### 6a. Architecture Overview

- Which components or services are affected
- Which files will be created/modified
- Data flow or interaction diagram (text-based)

### 6b. Task Breakdown

For each task, define:

- **Task ID**: `T-01`, `T-02`, etc.
- **Description**: What exactly to build
- **Files**: Exact files to create or modify
- **Dependencies**: Which tasks block this one
- **Acceptance Criteria**: How to verify it's done (specific, testable)
- **Agent Assignment**: Which OPUS 4.6 agent type should handle this
- **Estimated Complexity**: S/M/L

### 6c. Verification Checkpoints

- Which project rules apply to each task
- Which verification agents should review each deliverable
- Test scenarios that must pass

### 6d. Sources and References

- Internal: List every project doc referenced with relative paths
- External: List every library doc, API reference, or guide consulted
- Code: List every source file referenced

### 6e. Risk Assessment

- What could go wrong
- What assumptions are we making
- What's the rollback plan

---

## Phase 7: Save START.md and Prepare for Session-Implement

Before finishing this session:

1. **Scope check**: Can this reasonably be implemented in one session?
2. **Completeness check**: Does every task have clear acceptance criteria and agent assignment?
3. **Dependency check**: Are task dependencies logical and ordered?
4. **Rule compliance preview**: Will the planned code comply with your project rules?
5. **Documentation verification**: Does START.md include the Documentation Verification Record from Phase 4?

**Write the complete plan to the session folder as `START.md`:**

```
.claude/sessions/Session_Mon_DD_YYYY_##/START.md
```

The START.md file should contain:

```markdown
# Session START: [Title]

| Field                 | Value                  |
| --------------------- | ---------------------- |
| **Date**              | YYYY-MM-DD             |
| **Session**           | Session_Mon_DD_YYYY_## |
| **Sprint**            | X — [Sprint Name]      |
| **Branch**            | `local-dev`            |
| **Scope**             | [One-line summary]     |
| **Estimated PR Size** | ~XXX lines             |

---

## Context Summary
[10-15 lines: where we are, what's next, current state]

## Previous Session Reference
- **Previous END.md**: [path to previous session's END.md]
- **Carried forward**: [what the previous session said to do next]

## Scope Boundary
**IN SCOPE**: [list]
**OUT OF SCOPE**: [list — with notes on WHEN these will be addressed]

## Documentation Verification Record

| Technology | Version Verified | Source   | Date       | Key Finding   |
| ---------- | ---------------- | -------- | ---------- | ------------- |
| [Lib Name] | X.Y.Z            | [Source] | YYYY-MM-DD | [Key finding] |

## Research Summary
### [Task Name]
- **Spec says**: [specification reference and key details]
- **Current code does**: [current implementation reference]
- **External confirms**: [library docs / API verification]

## Task Breakdown
| ID   | Task | Files | Agent | Complexity | Blocked By |
| ---- | ---- | ----- | ----- | ---------- | ---------- |
| T-01 | ...  | ...   | ...   | S/M/L      | —          |

## Task Details
### T-01: [Title]
- **Description**: ...
- **Acceptance Criteria**: ...
- **Project Rules**: [list applicable rule numbers]
- **Verification Agents**: [agent types that will review this]

## Verification Plan
[Which agents run, in what order, on what]

## Sources and References
- **Internal**: [list with relative paths]
- **External**: [list with URLs]
- **Code**: [list with file paths]

## Risk Assessment
[Risks, assumptions, and mitigations]
```

---

## Phase 8: Pair Planning with Codex (Second Perspective)

After completing the plan, deploy Codex as your **Pair Planner** for an independent review:

### 8a. Send Plan to Codex for Review

Use `/codex` or equivalent to send the completed plan for independent analysis:

```
Codex Prompt:
"Review this implementation plan for [title]. Read the session START.md.
Cross-reference against the project specs and current codebase. Identify:
1. Risks or blind spots I may have missed
2. Alternative approaches worth considering
3. Spec mismatches or incorrect assumptions
4. Dependency ordering issues
5. Any lessons from project memory that apply"
```

### 8b. Integrate Codex Feedback

- If Codex identifies valid risks → add to Risk Assessment section of START.md
- If Codex suggests better approaches → evaluate and update plan if warranted
- If Codex finds spec mismatches → fix before proceeding
- Document Codex's input in START.md under a "Codex Review" section

### 8c. Codex Background Research (Optional)

For complex sessions, run Codex in background to research:

- Current library API signatures
- Similar implementations in open-source projects
- Performance benchmarks or best practices

---

## Reminders

- **Do NOT write application code** — this session is planning ONLY
- **Do NOT skip the three-source verification** — plausible-sounding code is often wrong
- **Do NOT let scope creep** — if it doesn't fit in one PR, defer it
- **START.md is the contract** — session-implement will execute exactly what's in this file
- **Always consult Codex** — two AI perspectives eliminate blind spots
- **Document everything** — future you will need this context

---

## Autonomous Orchestrator Integration

When this command runs in autonomous mode:

**If you are STUCK and need human help** (ambiguous requirements, missing credentials, unresolvable merge conflict, critical decision):

```bash
echo "REASON: <one-line description of why you need help>" > .claude/orchestrator/NEEDS_INTERVENTION
```

The orchestrator will detect this file, pause, and notify the human. **Only create this file for genuine blockers** — not for warnings or minor issues.

**Do NOT** output special signal strings in your text. The orchestrator scans only the file, not your output.
