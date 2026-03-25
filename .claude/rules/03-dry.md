# DRY (Don't Repeat Yourself)

## Applies to: All code and configuration

### The Rule

Every piece of knowledge must have ONE unambiguous authoritative representation.

If knowledge is duplicated across 2+ locations, maintenance becomes a nightmare. One source gets updated, others don't. Bugs compound.

### Code DRY

If you write the same logic in 2 places, extract it. If you write it in 3 places, you've waited too long.

```typescript
// WRONG - Duplicated slug generation
function createBlogPost(title) {
  const slug = title.toLowerCase().replace(/\s+/g, "-");
  return { title, slug };
}

function createProduct(name) {
  const slug = name.toLowerCase().replace(/\s+/g, "-");
  return { name, slug };
}

// CORRECT - Shared helper
function generateSlug(text: string): string {
  return text.toLowerCase().replace(/\s+/g, "-");
}

function createBlogPost(title) {
  return { title, slug: generateSlug(title) };
}

function createProduct(name) {
  return { name, slug: generateSlug(name) };
}
```

### Configuration DRY

One source of truth for every configuration value:

- **Environment variables** — defined in `.env.example`, referenced everywhere
- **Database schemas** — one schema file, not repeated in migrations + ORM + tests
- **API constants** — URLs, timeouts, retry logic defined once
- **Feature flags** — centralized config, not scattered across code

```python
# WRONG - Database URL in multiple places
DB_URL_TESTS = "postgresql://localhost/test"
DB_URL_PROD = "postgresql://prod.example.com/db"

async def setup_db_tests():
    return await create_engine("postgresql://localhost/test")

async def setup_db_prod():
    return await create_engine("postgresql://prod.example.com/db")

# CORRECT - Environment-driven
DB_URL = os.getenv("DATABASE_URL")

async def setup_db():
    return await create_engine(DB_URL)
```

### Schema DRY

Define the shape ONCE, use everywhere:

- Pydantic/Zod models → used in API, validation, tests, docs
- Database schemas → source of truth for structure
- OpenAPI specs → auto-generated from types, not written by hand

```typescript
// WRONG - Schema defined twice
interface UserAPI {
  id: number;
  email: string;
  name: string;
}

type UserDB = {
  user_id: number;
  user_email: string;
  full_name: string;
};

// CORRECT - One schema, multiple views
const UserSchema = z.object({
  id: z.number(),
  email: z.string().email(),
  name: z.string(),
});

type User = z.infer<typeof UserSchema>;
// Use for API responses, DB mapping, validation
```

### Data Normalization

Avoid duplicate data representations:

```python
# WRONG - Duplicate data
user = {
  "name": "Alice",
  "email": "alice@example.com",
  "initials": "A"  # Derived from name, should not be stored
}

# CORRECT - Compute on demand
@property
def initials(self):
    return "".join(word[0] for word in self.name.split())
```

### Documentation DRY

Don't duplicate specs in code comments:

```python
# WRONG - Specs repeated in comments
def get_user(user_id: str) -> User:
    """
    Retrieve a user by ID from the database.
    Returns 404 if user not found.
    User must belong to the tenant of the authenticated user.
    Tenant isolation is required per COMP-AUDIT-003.
    """

# CORRECT - Reference the spec
def get_user(user_id: str) -> User:
    """Retrieve a user by ID. See COMP-AUDIT-003 for tenant isolation."""
```

Update the spec (`COMP-AUDIT-003`) once, not in every code comment.

### Constants and Magic Numbers

Never hardcode values that could change:

```typescript
// WRONG - Magic number
const maxRetries = 5;
const timeout = 30000;
const maxPageSize = 100;

// CORRECT - Named constants
const MAX_API_RETRIES = 5;
const REQUEST_TIMEOUT_MS = 30000;
const MAX_PAGE_SIZE = 100;

// EVEN BETTER - Centralized config
// config/constants.ts
export const API = {
  MAX_RETRIES: 5,
  TIMEOUT_MS: 30000,
  MAX_PAGE_SIZE: 100,
};
```

### When DRY Goes Too Far

DRY is a principle, not a religion. **Don't create premature abstractions:**

- 2 similar-but-different things = coincidence, not duplication
- Abstracting would make code harder to understand? Keep it concrete
- Three identical lines is better than a confusing abstraction

```python
# PROBABLY TOO DRY - Premature abstraction
def generic_formatter(data, format_type):
    if format_type == "email":
        return f"{data}@example.com"
    elif format_type == "phone":
        return f"+1{data}"

# BETTER - Clear intent
def format_email(address):
    return f"{address}@example.com"

def format_phone(number):
    return f"+1{number}"
```

### Detecting DRY Violations

Search for patterns:

- Same regex in multiple files → extract to util
- Same validation logic in multiple services → extract to shared validator
- Same SQL where clause → extract to helper or scope method
- Same error message repeated → define constant
- Same import paths → use alias or structure differently

### DRY Checklist

Before committing, ask:

- [ ] Is this logic defined anywhere else?
- [ ] Is this value hardcoded in multiple places?
- [ ] Is this config scattered across files?
- [ ] Does the same regex appear multiple times?
- [ ] Are similar types defined in different files?
- [ ] Is the same error handling duplicated?
