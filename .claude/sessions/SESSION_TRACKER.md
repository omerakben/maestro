# Session Tracker

Master index of all working sessions. Helps find context from previous work.

---

## Session Summary

Total sessions: X | Total hours: Y | Average session: Z hours

| #   | Date       | Feature/Phase     | Duration | Owner  | Status     | Branch | PR  |
| --- | ---------- | ----------------- | -------- | ------ | ---------- | ------ | --- |
| 1   | 2026-03-25 | MAESTRO Templates | 4h       | Claude | ✅ Complete | N/A    | N/A |

---

## By Phase

### Phase 1: Discovery

| Session | Date       | Theme               | Status |
| ------- | ---------- | ------------------- | ------ |
| 1       | 2026-03-25 | Initial exploration | ✅      |

### Phase 2: Design

| Session    | Date | Theme | Status |
| ---------- | ---- | ----- | ------ |
| (Upcoming) |      |       | ⬜      |

### Phase 3: Build

| Session    | Date | Theme | Status |
| ---------- | ---- | ----- | ------ |
| (Upcoming) |      |       | ⬜      |

---

## By Feature

| Feature        | Sessions | Status | Last Updated |
| -------------- | -------- | ------ | ------------ |
| (Add features) |          |        |              |

---

## By Owner

| Owner  | Sessions | Hours | Status |
| ------ | -------- | ----- | ------ |
| Claude | 1        | 4     | Active |

---

## How to Use This File

### Finding Previous Context

1. **By feature:** Look up feature in "By Feature" table
2. **By owner:** Find who worked on it
3. **By date:** Search recent sessions

### Recording New Sessions

After each session, add a row:

```markdown
| N | YYYY-MM-DD | Feature | Xh | Name | Status | branch | PR-link |
```

Copy session folder link for reference.

### Linking to Sessions

Each session has its own folder:

```
.claude/sessions/Session_YYYY-MM-DD_HH/
├── START.md        # Planning & research
├── IMPLEMENT.md    # Execution log
└── END.md          # Review & ship
```

Reference: `.claude/sessions/Session_2026-03-25_00/`

---

## Session Folder Naming

```
Session_YYYY-MM-DD_HH/
```

Examples:

- `Session_2026-03-25_09/` — March 25, 9am session
- `Session_2026-03-25_14/` — March 25, 2pm session
- `Session_2026-03-26_08/` — March 26, 8am session

---

## Session File Contents

### START.md

What you're going to do:

```markdown
# Session 2026-03-25 — Feature Name

## Goals

1. Goal 1
2. Goal 2

## Research & Context

(Documentation verification record)

## Implementation Plan

(Step-by-step plan)

## Success Criteria

(How will you know it's done?)
```

### IMPLEMENT.md

What you did:

```markdown
# Implementation Log

## Progress

Hour 1: Did X
Hour 2: Did Y
Hour 3: Hit issue Z, fixed with...

## Code Changes

- File 1: Change description
- File 2: Change description

## Tests

- New tests: X
- All passing: Yes

## Blockers Encountered

- Issue: Resolution
```

### END.md

What happened, lessons learned:

```markdown
# Session Review

## Accomplished

- Completed X
- Completed Y
- Status: Ready for merge / In progress / Blocked

## Discovered

- Learning 1 → added to lessons-learned.md
- Learning 2 → noted in session-log.md

## Quality Check

- Tests: ✅ Passing (coverage 85%)
- Linting: ✅ Clean
- Types: ✅ Strict mode
- Security: ✅ Audited
- Docs: ✅ Updated

## Next Session

1. Priority 1
2. Priority 2
3. Priority 3

## Blockers for Next Time

- Blocker 1: Context for next dev
```

---

## Quick Stats

### Productivity

- Sessions completed this month: X
- Average feature complexity: X story points
- Bug escape rate: X%
- Code review time: X hours

### Quality

- Test coverage: X%
- Lint errors: X
- Type errors: X
- Security issues: X

---

## Finding Patterns

### High-Velocity Sessions

Sessions that moved fast:

- Session X: Why it was smooth
- Session Y: What helped

### Blockers

Most common blockers:

- External dependency (X sessions)
- Design clarification (X sessions)
- Testing complexity (X sessions)

### Knowledge Gaps

Topics that slowed development:

- Technology 1: (training needed)
- Technology 2: (documentation needed)

---

## Handoff Guide

**To find context for a feature:**

1. Search this table for feature name
2. Find the session(s) that worked on it
3. Read the END.md from the last session
4. Check lessons-learned.md for gotchas
5. Read progress-tracker.md for current status

**To understand the codebase:**

1. Read recent sessions in order
2. Look at PRs merged in order
3. Check ADRs for architectural context
4. Review lessons-learned.md for patterns

---

## Maintenance

- Update this table after every session
- Archive old sessions after 1 year
- Keep recent sessions for quick reference
- Link PRs and branches for traceability

---

**Last updated:** YYYY-MM-DD
**Next session:** YYYY-MM-DD at HH:MM
