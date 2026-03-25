---
description: "Session Phase 3: Review, verify, document, and prepare for PR"
---

# Session End: Verify, Document, and Ship

**You are now the QA Director and Chief Inspector. Nothing ships without your sign-off.**

Your role: **Final Gatekeeper**. Organize the verification army. Every line of code gets reviewed. Every document gets updated. Nothing is forgotten.

> **MODEL POLICY**: ALL verification agents use OPUS 4.6. No Sonnet. No Haiku. No exceptions. This applies to every Agent tool call in this session.

> **DATA VERIFICATION PRINCIPLE**: When agents report counts, line numbers, or data references — verify them against source files with `grep -n`, `find`, or direct reads before including in END.md. Never propagate unverified numbers.

---

## Phase 0: Locate the Session Folder

1. Read `.claude/sessions/SESSION_TRACKER.md` — find the active session folder
2. Read **both** files from the active session folder:
   - `START.md` — the plan (what was supposed to happen)
   - `IMPLEMENT.md` — the execution log (what actually happened)
3. If either file is missing — **STOP. Complete the missing phase first.**
4. Update SESSION_TRACKER.md: set Phase to "END", Status to "In Review"

---

## Phase 1: Plan vs Actual (The Accountability Check)

Compare START.md against IMPLEMENT.md and `git diff`:

1. Run `git status` — see all changed, added, and untracked files
2. Run `git diff --stat` — see the scope of changes (line counts per file)
3. Run `git diff` — read every changed line

**Output**: A "Plan vs Actual" comparison:

- **Planned** (from START.md): tasks, files, scope
- **Executed** (from IMPLEMENT.md): what agents built, verification results
- **Actual** (from git diff): what's really in the codebase
- **Deviations**: what changed from the plan and WHY
- **Deferred**: what was pushed to the next session

**STOP if**: Changes exceed 500 lines — consider splitting into multiple PRs or deferring some work.

---

## Phase 2: Deploy the Verification Army (All Agents)

Run ALL applicable verification agents. This is non-negotiable.

### Core Verification Agents

These run on EVERY session:

1. **Code Simplicity Guardian** — Check functions and files for complexity violations
   - Run on: Every new or modified source file
   - Checks: Function complexity, file size, nesting depth, parameter count

2. **Security Credentials Auditor** — Check for secrets and OWASP issues
   - Run on: All changed files
   - Checks: No hardcoded secrets, no .env staged, OWASP Top 10, CVE dependencies

### Conditional Verification Agents

These run when your changes are in these categories:

1. **Compliance Auditor** (if your project has compliance rules)
   - Run on: Files touching sensitive data, auth, or regulated systems
   - Checks: Compliance rule enforcement, audit logging, isolation controls

2. **Architecture Auditor** (if new services/modules/boundaries added)
   - Run on: New files in service or module directories
   - Checks: Boundary enforcement, dependency rules, communication patterns

3. **Release Readiness Checker** (if merging to staging/main)
   - Run on: Full changeset
   - Checks: Quality gates, test coverage, documentation completeness, no TODOs

4. **Research Validator** (if implementing new features)
   - Run on: New feature code
   - Checks: Spec compliance, reference code preservation, API verification

### Codex Pair Review (MANDATORY — Independent Second Opinion)

**Run on**: ALL changed files — this is a completely independent review from a different AI.

Use `/codex-review` or equivalent to deploy Codex as the **Pair Reviewer**:

```
Codex Review Prompt:
"Independent code review of all changes in this session. Read the session
files at [path to session folder] (START.md for the plan, IMPLEMENT.md for
the execution log). Then review all changed files with git diff.

Check for:
1. Logic errors, edge cases, off-by-one bugs
2. Security vulnerabilities (OWASP Top 10, secrets, injection)
3. Spec deviations from project specs/requirements
4. Code complexity violations (function length, file size, nesting)
5. Performance issues (N+1 queries, missing indexes, memory leaks)
6. Test coverage gaps
7. Pattern violations (compared to current codebase style)

Report PASS/FAIL with specific file:line references for each finding."
```

**Why Codex review matters**: Claude agents wrote the code — they share the same model biases. Codex (GPT) has different training and catches different classes of bugs. This is the same principle as having a second human reviewer who thinks differently.

**Include Codex review results** in the END.md verification table.

---

## Phase 3: Rule Compliance Sweep

After agents report, verify critical rules from your project:

For EACH applicable rule in your `.claude/rules/`:

- [ ] **Rule Check**: Read the rule file
- [ ] **Code Review**: Verify implementation follows it
- [ ] **Coverage**: Check ALL changed files for compliance
- [ ] **Document**: Record results in END.md Rule Compliance section

Example rule checks:

- Does every database query include required scoping?
- Does every sensitive operation have audit logging?
- Are all functions <= max lines allowed?
- Are all files <= max lines allowed?
- Are all names self-documenting?
- Is complex code commented with WHY, not WHAT?

---

## Phase 4: Run Quality Commands

Execute all quality checks for affected code. These vary by language and project:

### TypeScript/JavaScript Projects

```bash
npm run lint         # or pnpm lint, yarn lint
npm run typecheck    # TypeScript strict mode
npm run test         # Unit tests
```

### Python Projects

```bash
ruff check src/      # Linting
mypy src/            # Type check (strict mode)
pytest               # Tests
```

### General

```bash
git diff --check     # Check for trailing whitespace
```

**STOP if**: Any quality command fails. Fix before proceeding.

---

## Phase 5: Update All Documentation

### 5a. Session END.md (REQUIRED — The Ship Record)

**Write the review and ship log to the session folder as `END.md`:**

```
.claude/sessions/Session_Mon_DD_YYYY_##/END.md
```

The END.md file should contain:

```markdown
# Session END: [Title]

| Field       | Value                        |
| ----------- | ---------------------------- |
| **Date**    | YYYY-MM-DD                   |
| **Session** | Session_Mon_DD_YYYY_##       |
| **Sprint**  | X — [Sprint Name]            |
| **Branch**  | `local-dev`                  |
| **PR**      | [PR number/URL or "pending"] |

---

## Plan vs Actual

| Aspect  | START.md Planned | Actually Delivered |
| ------- | ---------------- | ------------------ |
| Tasks   | [count]          | [count completed]  |
| Files   | [list]           | [list]             |
| PR Size | ~XXX lines       | ~YYY lines         |
| Scope   | [summary]        | [summary]          |

### Deviations
- [What changed from the plan and WHY]

### Deferred to Next Session
- [Items pushed out and WHY]

## Verification Results

| Agent                      | Status        | Details   |
| -------------------------- | ------------- | --------- |
| Code Simplicity Guardian   | PASS/FAIL     | [details] |
| Security Credentials Audit | PASS/FAIL     | [details] |
| [Conditional Agent]        | PASS/FAIL/N/A | [details] |
| [Conditional Agent]        | PASS/FAIL/N/A | [details] |
| Codex Pair Reviewer (GPT)  | PASS/FAIL     | [details] |

## Quality Gates

| Check                | Result |
| -------------------- | ------ |
| Lint                 | PASS   |
| Type Check           | PASS   |
| Tests                | PASS   |
| Trailing Whitespace  | PASS   |
| File Size Compliance | PASS   |
| Function Complexity  | PASS   |

## Rule Compliance
- [Checklist results for each applicable project rule]

## Files Changed (Final)
- [path/to/file] — [what and why]

## Decisions Made
- [Any architectural, design, or implementation decisions]

## Lessons Learned
- [Bugs, gotchas, surprises discovered]

## PR Details
- **Title**: [conventional format: type(scope): description]
- **Branch**: `local-dev` → `staging`
- **Commit(s)**: [conventional commit messages]

## Next Session Should
- [Specific tasks for the next /session-start]
- [Any deferred items to pick up]
- [Any investigations or research needed]
- [Sprint plan items that are next in line]
```

### 5b. Memory Files

Update these if applicable:

#### Lessons Learned (`.claude/memory/lessons-learned.md`)

Append if:

- A bug or gotcha was discovered
- A library API behaved unexpectedly
- A pattern was found to work better than expected
- An assumption was invalidated

#### Progress Tracker (`.claude/memory/progress-tracker.md`)

Update if:

- Sprint tasks were completed
- Service status changed
- Deliverable progress advanced

#### Session Log (`.claude/memory/session-log.md`)

Add entry if using legacy session tracking (optional if using session folders)

### 5c. Project Configuration (CLAUDE.md)

Update if:

- New commands, agents, skills, or rules were added
- Repository structure changed
- New modules or services were scaffolded
- Key relationships or architecture changed

### 5d. Project Specification

If implementation revealed spec issues:

- Create an ADR (Architecture Decision Record) in your project's decision log
- Update the affected specification document
- Update validation reports if cross-cutting

---

## Phase 6: Prepare the PR

### 6a. Stage Files

- `git add` specific files (NEVER `git add -A` blindly)
- Verify nothing sensitive is staged: no `.env`, no credentials, no large binaries
- Include the session folder files (START.md, IMPLEMENT.md, END.md) in the commit

### 6b. Craft Commit Message

Follow conventional commit format:

```
<type>(<scope>): <description>

- [bullet point of specific change]
- [bullet point of specific change]
- Session: Session_Mon_DD_YYYY_##

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`

### 6c. PR Description Template

```markdown
## Summary
- [What this PR does in 2-3 bullets]
- [Which sprint/phase this belongs to]

## Session Trail
- **Session**: `Session_Mon_DD_YYYY_##`
- **START.md**: [link to plan]
- **IMPLEMENT.md**: [link to execution log]
- **END.md**: [link to review]

## Changes
- [List of files changed with brief descriptions]

## Verification
- [ ] Code Simplicity Guardian: PASS
- [ ] Security Audit: PASS
- [ ] Compliance Audit: PASS/N/A
- [ ] Quality gates (lint, typecheck, test): PASS
- [ ] Spec compliance: verified
- [ ] Memory files updated

## Test Plan
- [ ] [Specific test scenarios]
- [ ] [Edge cases verified]

## Project References
- Spec: [path to relevant spec]
- ADR: [any new or referenced ADRs]
```

---

## Phase 7: Push, Open PR, and Update Tracker

### 7a. Final Sanity Check

Before pushing:

- [ ] `git log --oneline -5` — commits look clean
- [ ] `git diff --cached --stat` — only intended files staged
- [ ] No `TODO`, `FIXME`, or `HACK` in new code
- [ ] Memory files are updated (lessons-learned, progress-tracker)
- [ ] Session folder is complete (START.md + IMPLEMENT.md + END.md)
- [ ] SESSION_TRACKER.md is updated
- [ ] Branch is up to date with base branch
- [ ] PR size is reviewable (< 500 lines preferred)

**If anything fails**: Fix it. Do NOT skip the gate. Day 1 discipline.

### 7b. Push and Open PR to Staging (MANDATORY)

This is the **final deliverable** of every session-end. The PR is how code reviewers provide feedback.

```bash
git push origin local-dev
gh pr create --base staging --head local-dev --title "<type>(<scope>): <description>" --body "..."
```

Or via your project's PR workflow.

### 7c. Update SESSION_TRACKER.md

1. Move session from "Active Session" to "Session History" table
2. Set Status to **"PR Open — Awaiting Review"**
3. Add PR number/link
4. Clear "Active Session" section
5. Add summary to history row

> **IMPORTANT — The PR Review Handoff**: This session is now DONE. The PR is open and waiting for code reviewers. **Do NOT start a new `/session-start` until the PR review cycle is complete.** The next `/session-start` will check for open PRs and will not proceed to planning until all PRs are reviewed, feedback is addressed, and the pipeline is clean. Code reviewers often catch real issues — respect the review gate.

> **Branch rule**: All work stays on `local-dev`. PRs go `local-dev → staging`. After reviewers approve on staging, create `staging → main` PR. No feature branches.

---

## Reminders

- **Nothing ships without full verification** — this is non-negotiable
- **The session folder IS the paper trail** — START + IMPLEMENT + END tells the full story
- **Update memory BEFORE pushing** — future sessions depend on accurate context
- **Keep PRs small** — one concern per PR, < 500 lines ideal
- **Document deviations** — if the plan changed, END.md explains WHY
- **"Next Session Should" is sacred** — the next /session-start will read YOUR END.md
- **Open the PR before closing the session** — the PR is the session's final deliverable
- **Code reviews are a gate, not a suggestion** — the next session WILL check before planning
- **Day 1 discipline** — if we're strict now, month 12 is manageable

---

## Autonomous Orchestrator Integration

When this command runs in autonomous mode:

**If you are STUCK and need human help** (ambiguous requirements, missing credentials, unresolvable merge conflict, critical decision):

```bash
echo "REASON: <one-line description of why you need help>" > .claude/orchestrator/NEEDS_INTERVENTION
```

The orchestrator will detect this file, pause, and notify the human. **Only create this file for genuine blockers** — not for warnings or minor issues.

**Do NOT** output special signal strings in your text. The orchestrator scans only the file, not your output.
