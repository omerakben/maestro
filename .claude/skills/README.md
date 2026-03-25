# Skills Directory

Custom skills that auto-trigger based on file patterns or project context.

## What Are Skills?

Skills are specialized behaviors that invoke agents or workflows automatically when certain conditions are met:

- A file matching a pattern is opened
- A command is run
- The working directory changes
- Manual invocation via `/skill-name`

## Built-in Skills

Create skills for your tech stack. Examples:

### documentation-first-workflow

**Triggers on:** Any file being edited in docs/ or code files

**What it does:**

1. Reminds you to fetch current library docs before coding
2. Creates a verification record template
3. Checks for documentation updates

```yaml
---
name: Documentation-First Workflow
description: Ensures you verify current docs before implementing
trigger: file_open
pattern: "src/**/*.{ts,tsx,py,js}"
---
```

### context7-fetcher

**Triggers on:** Manual invocation `/context7`

**What it does:**

1. Lists major libraries in your tech stack
2. Fetches current docs via Context7
3. Creates a verification table

**Usage:** `/context7` during research phase

## Creating Your First Skill

1. **Identify your need** — What repeating task could be automated?
2. **Write the skill** — Create `.md` file with frontmatter
3. **Add trigger** — Pattern or manual command
4. **Test it** — Verify auto-trigger works

**Template:**

```markdown
---
name: Skill Name
description: What this skill does
trigger: manual  # or: file_open, file_change, cwd_change
pattern: "src/**/*.ts"  # if file-based trigger
---

# Skill Name

Your skill logic here.

Define what happens when triggered.
```

## Recommended Skills by Tech Stack

### Next.js/React Stack

- **React-Component-Generator** — Create component boilerplate
- **API-Route-Generator** — Create API route boilerplate
- **Tailwind-Color-Validator** — Ensure colors use design tokens
- **TypeScript-Strict-Check** — Verify strict mode enabled

### Python/FastAPI Stack

- **FastAPI-Route-Generator** — Create route boilerplate
- **Pydantic-Model-Generator** — Generate request/response models
- **SQLAlchemy-Query-Validator** — Ensure tenant scoping in queries
- **Python-Type-Checker** — Verify type hints

### Database Stack

- **Migration-Validator** — Check migrations for safety
- **Schema-Drift-Detector** — Detect ORM ↔ database mismatch
- **Query-Optimizer** — Suggest indexing

### General

- **Code-Review-Checklist** — Pre-review self-check
- **Release-Checklist** — Pre-deployment checks
- **Security-Scan** — Auto-run security agent
- **Documentation-Sync** — Update docs from code

## Skill Anatomy

Every skill has three parts:

### 1. Frontmatter (Metadata)

```yaml
---
name: Skill Display Name
description: Brief description
trigger: manual | file_open | file_change | cwd_change
pattern: glob pattern (optional)
effort: high | medium | low
---
```

### 2. Introduction

Brief explanation of what the skill does and why.

### 3. Logic

Step-by-step instructions or automation rules.

## Best Practices

- **Keep skills focused** — One job per skill
- **Make triggers specific** — Don't over-trigger
- **Provide options** — Let users skip if needed
- **Document assumptions** — What does this skill assume?

## Example: API Route Generator Skill

```markdown
---
name: API Route Generator
description: Auto-generates boilerplate for Next.js API routes with validation and auth
trigger: file_open
pattern: "app/api/**/*.ts"
effort: high
---

# API Route Generator

When you open a new API route file, this skill provides:

1. Boilerplate with auth validation
2. Input validation template
3. Error handling pattern
4. Logging setup

## Boilerplate Generated

- Import statements
- Auth middleware
- Validation schema (Zod)
- Error handling
- Logging setup

## What You Need to Add

- Route logic
- Database queries
- Response formatting
```

## Managing Skills

### Listing Skills

```bash
ls .claude/skills/
```

### Running Skills

**Manual:**

```bash
/skill-name
```

**Auto-trigger:**
Skills trigger automatically based on configuration.

### Disabling Skills

Comment out the trigger or delete the file.

### Updating Skills

Edit `.md` file directly. Changes take effect immediately.

## Testing Skills

1. Open a file matching the trigger pattern
2. Verify the skill activates
3. Follow the workflow steps
4. Provide feedback on usefulness

## Contributing Skills

Share useful skills with your team:

1. **Document clearly** — What does it do? Why?
2. **Test thoroughly** — Works in edge cases?
3. **Share in team repo** — Make it discoverable
4. **Update README** — Add to skills list

## Advanced: Skill Chains

Chain multiple skills for complex workflows:

```markdown
---
name: Feature Implementation
description: Complete workflow for new feature
skill-chain:
  - research-validator
  - documentation-first
  - code-generation
  - testing
  - release-readiness
---
```

First skill completes, then second auto-triggers, etc.
