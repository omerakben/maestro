# Progress Tracker

Feature and phase tracking. Updated after each session.

---

## Project Timeline

| Phase              | Target Dates       | Status    | Completion |
| ------------------ | ------------------ | --------- | ---------- |
| Phase 1: Discovery | YYYY-MM to YYYY-MM | ⬜ Pending | 0%         |
| Phase 2: Design    | YYYY-MM to YYYY-MM | ⬜ Pending | 0%         |
| Phase 3: Build     | YYYY-MM to YYYY-MM | ⬜ Pending | 0%         |
| Phase 4: Test      | YYYY-MM to YYYY-MM | ⬜ Pending | 0%         |
| Phase 5: Ship      | YYYY-MM to YYYY-MM | ⬜ Pending | 0%         |

**Current Phase:** Phase X — Detailed Breakdown Below

---

## Sprint Status

### Sprint 1 (Weeks 1-2)

**Theme:** (Describe sprint)

| Feature | Story Points | Status        | Owner | ETA        |
| ------- | ------------ | ------------- | ----- | ---------- |
| F-01    | 8            | ⬜ Pending     | TBD   | YYYY-MM-DD |
| F-02    | 5            | 🟡 In Progress | Alice | YYYY-MM-DD |
| F-03    | 3            | ✅ Done        | Bob   | YYYY-MM-DD |

**Sprint Total:** 16 points | **Completed:** 3 points (19%)

---

## Feature Matrix

| Category      | Feature       | Story | Status | Owner   | Notes           |
| ------------- | ------------- | ----- | ------ | ------- | --------------- |
| Core Platform | User Auth     | F-01  | ✅      | Alice   | -               |
| Core Platform | Onboarding    | F-02  | 🟡      | Bob     | Awaiting design |
| Core Platform | Dashboar      | F-03  | ⬜      | Charlie | Blocked on F-02 |
| API           | REST API      | F-04  | ⬜      | TBD     | -               |
| Database      | Schema Design | F-05  | ✅      | Alice   | Reviewed Mar 20 |

**Legend:**

- ✅ Done
- 🟡 In Progress
- ⬜ Pending/Blocked
- 🔴 At Risk

---

## Blockers & Risks

### Critical (Blocking Shipping)

| Blocker                 | Impact           | Owner   | ETA to Resolve |
| ----------------------- | ---------------- | ------- | -------------- |
| Security review pending | Cannot ship F-10 | Charlie | Mar 30         |
| (Add others)            |                  |         |                |

**Action:** (What's being done?)

### High (Worth Monitoring)

| Risk           | Probability | Impact      | Mitigation        |
| -------------- | ----------- | ----------- | ----------------- |
| API rate limit | High        | Performance | Implement caching |
| (Add others)   |             |             |                   |

---

## Velocity & Burndown

### Sprint Velocity

| Sprint   | Planned | Completed | Velocity |
| -------- | ------- | --------- | -------- |
| Sprint 1 | 16      | 10        | 62%      |
| Sprint 2 | 20      | 18        | 90%      |
| Sprint 3 | 18      | ?         | ?        |

**Trend:** Improving velocity

---

## Quality Metrics

| Metric            | Target | Current | Status         |
| ----------------- | ------ | ------- | -------------- |
| Test coverage     | 80%    | 72%     | 🟡 Below target |
| Code review time  | <24h   | 36h     | 🔴 Slow         |
| Bug escape rate   | <1%    | 2%      | 🔴 High         |
| Performance (p95) | <200ms | 150ms   | ✅ Good         |

---

## Dependency Status

| Dependency         | Status      | Version | Last Check |
| ------------------ | ----------- | ------- | ---------- |
| Database migration | ✅ Complete  | v3      | Mar 25     |
| API contract       | ⬜ In review | v2.1    | Mar 24     |
| Design system      | 🟡 90%       | v1.0    | Mar 20     |

---

## Recent Session Progress

**Session 2026-03-25:**

- Completed: Feature F-02 implementation
- Discovered: Performance issue in F-03
- In progress: Code review
- Next: Merge and deploy to staging

**Previous sessions:** See `session-log.md`

---

## Key Decisions This Week

- ADR-045: Use Redis for session cache (approved Mar 24)
- ADR-046: Deploy to AWS not GCP (approved Mar 23)

See `.claude/rules/06-documentation.md` for ADR format.

---

## Next Steps (Top Priority)

1. **This week:**
   - [ ] Complete F-04 implementation
   - [ ] Fix database migration issue
   - [ ] Code review F-02
   - [ ] Prepare staging deployment

2. **Next week:**
   - [ ] E2E testing
   - [ ] Performance testing
   - [ ] Security audit
   - [ ] Deployment readiness check

3. **Later:**
   - [ ] (Add more items)

---

## Handoff Notes

**For next developer:**

- Careful with database migration, see lessons-learned.md
- Security review still pending (ADR-042)
- Test environment may need reset
- Contact: (name) for context

---

**Last updated:** YYYY-MM-DD — (who)
