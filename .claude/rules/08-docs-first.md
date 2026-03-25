# Documentation-First Protocol

## Applies to: ALL implementation work. No exceptions.

### The Iron Rule

**NEVER write a single line of application code until you have read the CURRENT documentation for every library you will use.**

Not from memory. Not from training data. From the actual source, fetched today.

### Why LLM Memory Is Dangerous

| What LLMs Think             | What's Actually True                               |
| --------------------------- | -------------------------------------------------- |
| AI SDK 4.x patterns         | AI SDK 6 API completely different                  |
| NextAuth v4 usage           | NextAuth v5 uses `auth()` not `getServerSession()` |
| Drizzle `push` syntax       | Drizzle changed CLI flags between versions         |
| Model IDs from 6 months ago | Models renamed/retired constantly                  |
| `text-embedding-ada-002`    | `text-embedding-3-large` is current                |
| PostgreSQL JSON syntax      | JSONB operations may have changed                  |
| React hook patterns         | React 19 has different behavior                    |

This isn't paranoia. This is how projects get stuck for weeks debugging code that worked in 2023 but broke in 2026.

### The Three-Step Protocol

```
1. FETCH  →  Get current docs (Context7, official sites, GitHub)
2. VERIFY →  Compare what docs say vs. what you "know" — note DIFFERENCES
3. RECORD →  Write verified versions into your session notes
```

### Step 1: Fetch Current Documentation

Use these tools in order:

**A. Context7 (Fastest)**

Context7 has curated docs for major frameworks. Syntax:

```
Context7: /org/project
Context7: /org/project/version
```

**Common libraries:**

```
Context7: /llmstxt/nextjs_llms_txt          (Next.js)
Context7: /facebook/react                    (React)
Context7: /microsoft/TypeScript              (TypeScript)
Context7: /tiangolo/fastapi                  (FastAPI)
Context7: /sqlalchemy/sqlalchemy             (SQLAlchemy)
Context7: /drizzle-team/drizzle-orm-docs    (Drizzle ORM)
Context7: /nextauthjs/next-auth             (NextAuth)
Context7: /tailwindlabs/tailwindcss.com     (Tailwind)
Context7: /colinhacks/zod                   (Zod)
Context7: /vercel/ai                        (AI SDK)
Context7: /postgres/postgres                (PostgreSQL)
Context7: /redis/redis                      (Redis)
```

**B. Official Documentation Sites**

- Next.js: nextjs.org/docs
- React: react.dev
- FastAPI: fastapi.tiangolo.com
- PostgreSQL: postgresql.org/docs
- Drizzle: orm.drizzle.team
- AI SDK: sdk.vercel.ai

**C. Release Notes & Changelogs**

- GitHub releases page: `github.com/org/repo/releases`
- npm: `npm info <package>` or npmjs.com
- PyPI: `pip show <package>` or pypi.org

### Step 2: Verify Against Your Assumptions

Create a verification table:

| Technology | Your "Knowledge"                    | Actual Docs Say           | Match? | Notes                     |
| ---------- | ----------------------------------- | ------------------------- | ------ | ------------------------- |
| Next.js 16 | App Router with getServerSession    | App Router with `auth()`  | ❌ NO  | NextAuth v5 API different |
| AI SDK 6   | `generateText()` and `streamText()` | Confirmed, no changes     | ✅ YES | API stable                |
| Drizzle    | `drizzle-kit push`                  | Now `drizzle-kit db push` | ❌ NO  | Flag name changed         |
| Claude API | `claude-opus-4-20250514`            | Model ID correct          | ✅ YES | No change                 |

**Red flags (❌) require action:** Don't code until resolved.

### Step 3: Record Verification

Add to your session notes or `.claude/memory/session-log.md`:

```markdown
## Documentation Verification — Session 2026-03-25

### Before Writing Code

| Library    | Version      | Verified Via       | Status     | Key Finding                           |
| ---------- | ------------ | ------------------ | ---------- | ------------------------------------- |
| Next.js    | 16.1.6       | Context7           | ✓ VERIFIED | No breaking changes in 16.1.x         |
| AI SDK     | 6.0.2        | GitHub releases    | ✓ VERIFIED | `tool()` API stable                   |
| Drizzle    | 0.38.1       | npm changelog      | ✓ VERIFIED | `db push` not `push`                  |
| NextAuth   | 5.0.x        | Context7           | ✓ VERIFIED | Use `auth()` not `getServerSession()` |
| Claude API | Mar 25, 2026 | docs.anthropic.com | ✓ VERIFIED | `claude-opus-4-6-20250514` current    |

All verifications complete. No conflicts. Ready to code.
```

### What Must Be Verified (Every Session)

Before writing ANY code using a library:

- [ ] **Current version number** — `npm info <package> version`
- [ ] **Import paths** — Do they match docs?
- [ ] **Function signatures** — Parameters, types, return values
- [ ] **Configuration format** — Config files, env vars
- [ ] **Breaking changes** — Check changelog for version you're targeting
- [ ] **Deprecated APIs** — What was removed or renamed
- [ ] **Security notes** — Any auth/encryption best practices changed?
- [ ] **Performance limits** — Rate limits, timeouts, batch sizes

### AI Model Verification (CRITICAL)

AI models change faster than any library.

**Never trust model IDs from memory.**

Before any code using AI models:

```markdown
## AI Model Verification

| Provider  | Model Name               | Source              | Verified | Notes          |
| --------- | ------------------------ | ------------------- | -------- | -------------- |
| Anthropic | claude-opus-4-6-20250514 | docs.anthropic.com  | 3/25/26  | Current model  |
| OpenAI    | gpt-4o                   | platform.openai.com | 3/25/26  | Flagship model |
| Google    | gemini-3.1-pro           | ai.google.dev       | 3/25/26  | Current        |

Verify:

- [ ] Model exists (isn't deprecated)
- [ ] Model ID is exact (no typos)
- [ ] Context window matches assumptions
- [ ] Pricing is current
- [ ] API compatibility confirmed
```

### When Documentation Conflicts

**Spec says X, but library docs say Y:**

1. **Identify the conflict** — Document it clearly
2. **Determine authority** — Library docs win for API signatures
3. **Create an ADR** — Document the decision
4. **Update the spec** — Reflect current library reality
5. **Don't code until resolved** — Ambiguity leads to bugs

Example ADR:

```markdown
# ADR-XXX: Next.js Auth Implementation with NextAuth v5

## Context

Our spec references NextAuth v4 `getServerSession()`.
NextAuth v5 uses `auth()` function instead.

## Decision

We will use NextAuth v5 `auth()` API (current version).
Update spec to reflect this.

## Consequences

- All auth middleware uses `auth()`
- No compatibility with older NextAuth patterns
- Must document this for future maintainers
```

### Red Flags — Don't Code If You See These

```
❌ "I'm pretty sure the API is..."
✓ "Let me verify the current API"

❌ "This library works like it used to..."
✓ "Let me check the changelog for breaking changes"

❌ "The docs must be outdated..."
✓ "The docs are the source of truth, update your assumptions"

❌ "Everyone uses it this way..."
✓ "Let me verify against the official documentation"

❌ "I learned this 6 months ago..."
✓ "Let me check if it's still current"
```

### Enforcement

- Sessions must include a "Documentation Verification" section
- Code review checks for verification records
- Blocking: No code merged without verification
- Blocking: AI model IDs verified against provider docs

### Template for Your Session

Every session START.md should include:

```markdown
# Session 2026-MM-DD — Feature Name

## Documentation Verification ✓

Before implementation, verified:

| Technology | Version | Source         | Status | Notes              |
| ---------- | ------- | -------------- | ------ | ------------------ |
| Next.js    | 16.1.6  | Context7       | ✓      | Stable             |
| React      | 19.0.1  | Context7       | ✓      | Stable             |
| AI SDK     | 6.0.2   | npm            | ✓      | No changes         |
| FastAPI    | 0.110.x | official docs  | ✓      | No changes         |
| Claude API | current | anthropic docs | ✓      | Verified model IDs |

**Conclusion:** All libraries verified. No conflicts. Ready to code.
```

Never skip this step. It saves days of debugging later.
