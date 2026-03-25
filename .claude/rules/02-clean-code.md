# Clean Code & Simplicity

## Applies to: ALL code in this project. No exceptions.

### The Golden Rule

**Simple is ALWAYS better. If it's complex, simplify it or don't build it.**

Complexity is the enemy. Every piece of complex code is a liability. Fight complexity on day 1.

### Function Rules

- **Max 20 lines** per function. If longer, break it up.
- **Max 3 parameters**. If more, use an object or model.
- **Max 2 levels of nesting**. If deeper, extract to helper or use early returns.
- **One level of abstraction** per function. Don't mix orchestration with details.

```python
# WRONG - Mixed abstraction, deep nesting
async def process_document(doc):
    if doc.type == "pdf":
        if doc.size > 10_000_000:
            text = await extract_with_ocr(doc)
            if text:
                chunks = chunk_text(text, 800, 200)
                for chunk in chunks:
                    embedding = await embed(chunk)
                    await store_vector(embedding)
        else:
            text = await extract_pdf_text(doc)
            ...

# CORRECT - One abstraction level, early returns
async def process_document(doc: Document) -> ProcessingResult:
    text = await extract_text(doc)
    chunks = chunk_text(text, size=800, overlap=200)
    embeddings = await embed_chunks(chunks)
    await store_vectors(doc.id, embeddings)
    return ProcessingResult(chunk_count=len(chunks))
```

### File Rules

- **Max 300 lines** per file. If longer, the module does too much.
- **One concept per file**. Don't put helpers, types, and business logic together.

Break files by responsibility:

```
src/
├── models/               # Data types only
│   └── user.ts
├── services/             # Business logic
│   └── user-service.ts
├── routes/               # HTTP endpoints
│   └── user-routes.ts
├── utils/                # Shared helpers
│   └── validation.ts
└── types/                # Shared types
    └── index.ts
```

### Naming Rules

- Names should be **self-documenting**. If you need a comment to explain, rename it.
- **Booleans** start with `is_`, `has_`, `can_`, `should_`
- **Functions** start with verbs: `get_`, `create_`, `validate_`, `process_`
- **Constants** are SCREAMING_SNAKE_CASE
- **No abbreviations** unless universally understood (`id`, `url`, `db`, `api`)

```typescript
// WRONG
const d = user.createdAt;
const processing = fetchData();
const MAXSIZE = 1000;
const usr = "john";

// CORRECT
const createdAt = user.createdAt;
const isProcessing = fetchData();
const MAX_UPLOAD_SIZE = 1000;
const username = "john";
```

### Comments

- **Don't comment WHAT** the code does — the code should say that
- **Do comment WHY** — especially business rules and non-obvious constraints
- **Delete commented-out code** — that's what git is for

```python
# WRONG - Stating what code does
user = User.query.filter(User.id == 1).first()  # Get user with ID 1
user.status = "active"  # Set status to active
db.commit()  # Save to database

# CORRECT - Explaining why
# Activate user immediately upon first login (see COMP-AUDIT-003)
user = User.query.filter(User.id == 1).first()
user.status = "active"
db.commit()
```

### Imports Organization

- Group imports: standard library, third-party, local
- Order alphabetically within groups
- Keep import list short (max 15 items)

```python
# Standard library
import os
from typing import Optional

# Third-party
from fastapi import FastAPI, Depends
import sqlalchemy as sa

# Local
from .models import User
from .config import Settings
```

### Variable Scope

- Keep variable scope as small as possible
- Declare variables close to usage
- Don't reuse variables for different purposes

```python
# WRONG - Scope too large
def process_users():
    users = get_all_users()
    result = []
    for user in users:
        if user.active:
            result.append(user.email)
    return result

# CORRECT - Scope minimal
def get_active_user_emails():
    users = get_all_users()
    active_users = [u for u in users if u.active]
    return [u.email for u in active_users]

# EVEN BETTER - One-liner
def get_active_user_emails():
    return [u.email for u in get_all_users() if u.active]
```

### Conditional Complexity

- Use early returns to flatten logic
- Extract complex conditions to variables
- Keep boolean logic simple (max 2 conditions)

```typescript
// WRONG - Nested conditions
function checkAccess(user, resource) {
  if (user) {
    if (user.roles.includes("admin")) {
      return true;
    } else if (user.roles.includes("editor") && resource.owner === user.id) {
      return true;
    }
  }
  return false;
}

// CORRECT - Early returns, readable
function checkAccess(user: User, resource: Resource): boolean {
  if (!user) return false;

  const isAdmin = user.roles.includes("admin");
  const isOwner = resource.owner === user.id;
  const isEditor = user.roles.includes("editor");

  return isAdmin || (isEditor && isOwner);
}
```

### DRY (Don't Repeat Yourself)

- If you write code in 2 places, extract it
- If you write it in 3 places, you've waited too long

```python
# WRONG - Duplicated tenant scoping
async def get_assistants(user):
    return await db.execute(
        select(Assistant).where(Assistant.tenant_id == user.tenant_id)
    )

async def get_conversations(user):
    return await db.execute(
        select(Conversation).where(Conversation.tenant_id == user.tenant_id)
    )

# CORRECT - Shared helper
async def get_tenant_scoped(model, user):
    return await db.execute(
        select(model).where(model.tenant_id == user.tenant_id)
    )
```

### Class Simplicity

- **Max 7 methods** per class (excluding getters/setters)
- Keep constructor simple
- One responsibility per class
- Favor composition over inheritance

### Complexity Limits Checklist

Before committing:

- [ ] No function longer than 20 lines
- [ ] No file longer than 300 lines
- [ ] No more than 3 function parameters
- [ ] No more than 2 nesting levels
- [ ] No more than 2 conditions per boolean
- [ ] All variable names reveal intent
- [ ] No duplicate logic
- [ ] All comments explain WHY, not WHAT
