# Research Before Code

## Applies to: ALL implementation work

### The Rule

Before writing any application code, verify against **THREE sources:**

1. **Project specification** — What the spec says to build
2. **Reference code** — How similar features exist today
3. **External verification** — Current library docs fetched today

### Why This Matters

AI generates plausible but wrong code. Library APIs change. The reference implementation has workarounds for real bugs you'll forget.

Building on assumptions costs weeks of rework. Research costs hours.

### Source 1: Project Specification

Find what the spec says:

- Service specifications document the contract
- API specifications define endpoints
- Feature requirements specify acceptance criteria
- Database schemas show data structure
- ADRs explain design decisions

**Search locations** (customize):

```
docs/specs/
docs/architecture/
docs/api/
docs/database/
docs/adr/
README.md
FEATURES.md
```

**Example search:**

```bash
grep -r "user authentication" docs/
find docs/specs -name "*auth*"
```

### Source 2: Reference Code

Search your existing implementation:

- How does the similar feature work today?
- What edge cases are handled?
- What workarounds exist?
- What's the data flow?
- How is error handling done?
- What performance optimizations are used?

**Search locations** (customize):

```
src/
lib/
services/
examples/
tests/
```

**Example search:**

```bash
find src -name "*auth*" -type f
grep -r "JWT token" src/
```

### Source 3: External Verification

Verify against current library documentation:

- Library version and breaking changes
- API signatures and options
- Security best practices
- Performance limits
- Known issues and workarounds

**Tools:**

- Context7 for framework docs
- Official documentation sites
- GitHub release notes and issues
- Library changelogs
- Stack Overflow (reference, not source of truth)

### Verification Checklist

Complete this before implementation:

**Specification:**

- [ ] Feature exists in spec
- [ ] API contract documented
- [ ] Data schema documented
- [ ] Acceptance criteria clear
- [ ] Related specs reviewed
- [ ] Acceptance criteria defined

**Reference Code:**

- [ ] Similar feature found in codebase
- [ ] Data flow understood
- [ ] Error handling patterns identified
- [ ] Edge cases documented
- [ ] Known issues listed
- [ ] Performance approach clear

**External Verification:**

- [ ] Library version confirmed (npm, pip)
- [ ] Current API signatures verified
- [ ] Breaking changes reviewed
- [ ] Security notes captured
- [ ] Performance limits noted
- [ ] Dependencies compatible

### Conflict Resolution

When sources contradict:

1. **Specification vs Reference Code** — Spec wins (intentional change)
2. **Specification vs Library Docs** — Library wins (library is source of truth for API)
3. **Reference Code vs Library Docs** — Library wins (reference may be outdated)

When conflicts occur: **Create an ADR documenting the decision.**

### Documentation Verification Template

Include in every session START.md:

```markdown
## Research & Verification Record

### Feature: User Authentication with JWT

#### Source 1: Specification

- ✓ Auth spec: `docs/AUTHENTICATION.md`
- ✓ API contract: `/api/v1/auth/login` defined
- ✓ Token format: JWT with RS256 signature
- ✓ Refresh flow: Yes, documented
- Status: CLEAR

#### Source 2: Reference Code

- ✓ Existing token handling: `src/lib/auth/tokens.ts`
- ✓ Refresh flow: Found in `src/api/auth/refresh.ts`
- ✓ Error handling: Standard pattern used
- ✓ No known issues
- Status: CLEAR

#### Source 3: External Verification

- ✓ Framework: Next.js 16.1.6 (stable, no breaking changes)
- ✓ NextAuth v5: `auth()` API stable
- ✓ JWT library: jsonwebtoken 9.1.2 (current)
- ✓ Security: RS256 recommended, no issues noted
- Status: CLEAR

#### Final Verdict: ✅ PROCEED

All sources align. No conflicts.
Implementation can begin.
```

### Quick Reference: Common Libraries

Before coding, verify these:

| Technology     | How to Verify                                       |
| -------------- | --------------------------------------------------- |
| **Next.js**    | `npm info next version`, Context7: Next.js docs     |
| **React**      | `npm info react version`, Context7: React docs      |
| **TypeScript** | `npm info typescript version`, TypeScript changelog |
| **Python**     | `python --version`, Python docs                     |
| **FastAPI**    | `pip show fastapi`, FastAPI docs                    |
| **PostgreSQL** | `SELECT version();`, PostgreSQL docs                |
| **Redis**      | `redis-cli --version`, Redis docs                   |
| **JWT**        | `npm info jsonwebtoken version`, library readme     |
| **Claude API** | docs.anthropic.com/en/docs/about-claude/models      |
| **OpenAI API** | platform.openai.com/docs/models                     |

### Verification Commands

```bash
# Check package versions
npm info <package> version
pip show <package>
npm view <package> version

# Check breaking changes
npm view <package> CHANGELOG
pip index versions <package>
git log --oneline <library> -- # If in repo

# Check documentation
npm info <package> homepage
npm info <package> bugs

# Check security advisories
npm audit
pip audit
```

### Common Pitfalls

**Pitfall 1: Trusting LLM Knowledge Cutoff**

```
❌ "I know how to use Next.js 16"
✓ "Let me verify Next.js 16 API via Context7"
```

**Pitfall 2: Skipping the Reference Code**

```
❌ "The spec says to do X, so let's implement it"
✓ "The spec says X, reference code shows Y workaround,
   let's verify why the workaround exists"
```

**Pitfall 3: Using Old Library Patterns**

```
❌ "I've used Drizzle ORM before, I know how it works"
✓ "Let me check the current Drizzle docs to verify
   migration syntax hasn't changed"
```

**Pitfall 4: Assuming Security is the Same**

```
❌ "JWT tokens are always secure"
✓ "Let me verify token storage, transmission, and
   rotation are secure for this implementation"
```

### Documenting Assumptions

If you must make assumptions (time pressure, unclear docs):

```markdown
## Assumptions Made

1. **JWT token rotation** — Assumed 1-hour expiry,
   awaiting clarification from architecture team

2. **MFA support** — Spec says "future consideration",
   implementing as extensible point for now

3. **Error messages** — Assuming users see generic errors,
   logging details for support team

**Action items:**

- [ ] Confirm token expiry with team (Session N)
- [ ] Get MFA requirements (Session N)
- [ ] Review error logging strategy (Session N)
```

Never leave assumptions in production code. Resolve them before shipping.
