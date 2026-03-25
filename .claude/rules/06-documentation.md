# Documentation Discipline

## Applies to: All work in this project

### Core Principle

**Documentation is code.** Every significant decision, discovery, and lesson learned MUST be captured.

Without documentation, knowledge vanishes when people leave. Documentation compounds over time — write it once, benefit forever.

### Where to Document What

| What                   | Where                                                      | Format               |
| ---------------------- | ---------------------------------------------------------- | -------------------- |
| Architecture decisions | `docs/adr/`                                                | ADR template         |
| Bug discoveries        | `.claude/memory/lessons-learned.md`                        | Bullet points        |
| Session progress       | `.claude/memory/session-log.md`                            | Date-stamped entries |
| Feature status         | `docs/FEATURES.md` or `.claude/memory/progress-tracker.md` | Table                |
| Operational procedures | `docs/runbooks/`                                           | Step-by-step         |
| API changes            | `docs/API.md` or `CHANGELOG.md`                            | Versioned entries    |
| Database schema        | `docs/DATABASE.md` or `schema.sql`                         | Diagram + DDL        |
| Configuration          | `docs/CONFIG.md` or `.env.example`                         | Documented examples  |

### ADR Format

Architecture Decision Records capture the why behind technical choices.

**File:** `docs/adr/ADR-NNN-title.md`

```markdown
# ADR-001: Use PostgreSQL for primary database

| Field    | Value      |
| -------- | ---------- |
| Status   | Accepted   |
| Date     | 2026-03-25 |
| Deciders | Team leads |

## Context

We need a database that supports complex queries, ACID transactions, and large datasets.

## Decision

We will use PostgreSQL as our primary relational database.

## Consequences

**Positive:**

- Strong ACID guarantees
- Excellent query performance
- Rich query language (window functions, CTEs, etc.)
- Vibrant ecosystem and community

**Negative:**

- Requires separate server management
- Scaling to sharding is complex
- Data warehouse features less mature than Snowflake

## Alternatives Considered

- MySQL: Good, but lacks window functions
- SQLite: Good for local dev, not suitable for production
- MongoDB: No ACID transactions across documents

## Links

- PostgreSQL docs: https://postgresql.org/docs/
- Related ADRs: ADR-002 (ORM choice), ADR-003 (hosting)
```

### Session Documentation

After each working session, update `.claude/memory/session-log.md`:

```markdown
## Session 2026-03-25 — Authentication Refactor

**What was accomplished:**

- Implemented JWT token refresh flow
- Added rate limiting to auth endpoints
- Created token blacklist table for logout

**What was discovered:**

- NextAuth v5 token refresh is simpler than v4 (see lessons-learned.md)
- Need to add index on blacklist.created_at for cleanup queries

**What's next:**

- Implement auth middleware
- Add MFA support
- Deploy to staging

**Blockers:**

- Waiting for security review of token strategy (ADR-042)
```

### Lessons Learned

Document bugs, gotchas, and non-obvious patterns in `.claude/memory/lessons-learned.md`:

````markdown
# Lessons Learned

## Category: Database

### Postgres JSONB Indexing

When querying JSONB columns, always create a GIN index:

```sql
CREATE INDEX idx_user_metadata ON users USING gin(metadata);
```
````

Without it, JSONB queries are full table scans. Learned the hard way in Session 12.

### N+1 Query Problem

SQLAlchemy doesn't auto-load relationships. Use `selectinload()` or `joinedload()`:

```python
query = select(User).options(selectinload(User.posts))
```

See Session 8 — caused 10x slowdown in user list.

## Category: Testing

### Playwright Timing Issues

`page.click()` can race with page updates. Always use `waitForLoadState()`:

```javascript
await page.click("button");
await page.waitForLoadState("networkidle");
```

## Category: API Design

### Version URLs, Not Headers

Never use Accept-Version header. Version in URL:

- ✓ `/api/v1/users`
- ✗ `/api/users` with Accept-Version header

Headers get lost in proxies. URLs are debuggable.
See ADR-045.

## Category: Performance

### Redis Serialization

JSON.stringify() is slower than pickle for large objects. Use msgpack for >100KB:

```python
import msgpack
redis.set(key, msgpack.packb(data))
```

Found during Session 15 profiling.

````

### Progress Tracking

Update `.claude/memory/progress-tracker.md` with feature and sprint status:

```markdown
# Progress Tracker

## Phase 2: Authentication & Authorization (50% complete)

| Feature | Status | Owner | ETA |
|---------|--------|-------|-----|
| JWT tokens | ✅ Done | Alice | - |
| Token refresh | ✅ Done | Alice | - |
| MFA setup | 🟡 In Progress | Bob | Mar 30 |
| Role-based access | ⬜ Not Started | Charlie | Apr 5 |
| Audit logging | ⬜ Not Started | TBD | Apr 10 |

**Blockers:**
- Security review of token strategy (awaiting review)
- MFA library compatibility (investigating)

**Risks:**
- Token rotation complexity may require redesign
- Rate limiting may need tuning in staging
````

### Code Documentation Standards

**Docstrings:**

```python
def get_user_by_email(email: str) -> Optional[User]:
    """
    Retrieve a user by email address.

    Args:
        email: User's email address (case-insensitive)

    Returns:
        User object if found, None otherwise

    Raises:
        DatabaseError: If database connection fails

    See Also:
        get_user_by_id() — lookup by user ID
        ADR-012 — explains tenant isolation strategy
    """
```

**Comments (WHY not WHAT):**

```python
# WRONG
x = user.created_at  # Get creation time
y = datetime.now()   # Current time
diff = (y - x).days  # Calculate difference

# CORRECT
account_age_days = (datetime.now() - user.created_at).days
# New accounts (< 7 days) bypass email verification per ADR-089
if account_age_days < 7:
    skip_verification = True
```

### Keeping Documentation Fresh

**Never let documentation go stale.** Stale docs are worse than no docs.

When code changes:

1. Update relevant `.md` files
2. Update code comments if logic changed
3. Update API docs if endpoints changed
4. Update ADR if decision was reversed
5. Log the change in `CHANGELOG.md`

**Automation:** Use CI/CD to validate:

```bash
# Check links in docs
markdown-link-check docs/**/*.md

# Check spelling
cspell docs/**/*.md

# Validate YAML/JSON in docs
yamllint docs/**/*.yaml
jsonlint docs/**/*.json
```

### Documentation Checklist

Before committing significant changes:

- [ ] Updated CHANGELOG.md with brief summary
- [ ] Updated relevant README sections
- [ ] Updated inline code comments if logic changed
- [ ] Created/updated ADR if architectural decision made
- [ ] Updated session log with progress
- [ ] Updated progress tracker with status
- [ ] Updated API docs if endpoints changed
- [ ] Added to lessons-learned.md if gotcha/pattern discovered

### README Requirements

Every major component should have a README:

```
docs/
├── README.md                 # Project overview
├── GETTING_STARTED.md        # Installation + quick start
├── ARCHITECTURE.md           # System design
├── API.md                    # API documentation
├── DATABASE.md               # Schema and queries
├── DEPLOYMENT.md             # How to deploy
├── CONTRIBUTING.md           # Development guidelines
├── TROUBLESHOOTING.md        # Common issues
└── adr/                      # Architecture decisions
    ├── ADR-001-choice.md
    └── ADR-002-choice.md

services/
├── auth/README.md            # Auth service docs
├── api/README.md             # API service docs
└── ...
```

### Documentation Tools

Recommended tools for managing documentation:

- **Markdown:** Keep docs in version control
- **MkDocs:** Build beautiful doc sites from Markdown
- **Diagrams:** Use Mermaid for flowcharts and architecture diagrams
- **Swagger/OpenAPI:** Auto-generate API docs from code
- **Changelog.md:** Track release notes automatically
