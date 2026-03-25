# SOLID Principles

## Applies to: All application code

SOLID helps you write code that's easy to test, modify, and extend.

### Single Responsibility Principle (SRP)

Every module, class, and function has **ONE reason to change**.

```python
# WRONG - Route doing business logic, DB access, AND email
@router.post("/v1/assistants")
async def create_assistant(data: AssistantCreate, db: AsyncSession = Depends(get_db)):
    assistant = Assistant(**data.model_dump())
    db.add(assistant)
    await db.commit()
    await send_email(data.teacher_email, "Assistant created")
    return assistant

# CORRECT - Route delegates to service
@router.post("/v1/assistants")
async def create_assistant(
    data: AssistantCreate,
    service: AssistantService = Depends(get_assistant_service),
) -> AssistantResponse:
    return await service.create(data)
```

The service handles creation, the route handles HTTP. Changes to business logic don't touch the route.

### Open/Closed Principle (OCP)

Classes should be **open for extension, closed for modification**.

New behavior should be addable without changing existing code.

```typescript
// WRONG - Adding new model requires modifying the function
function generateResponse(model: string) {
  if (model === "gpt-4") {
    return new GPT4Provider();
  } else if (model === "claude") {
    return new ClaudeProvider();
  }
  // Adding new model requires changing this function
}

// CORRECT - Extensible through strategy
interface LLMProvider {
  generate(prompt: string): Promise<string>;
}

const providers = new Map<string, LLMProvider>([
  ["gpt-4", new GPT4Provider()],
  ["claude", new ClaudeProvider()],
]);

function generateResponse(model: string): LLMProvider {
  const provider = providers.get(model);
  if (!provider) throw new Error(`Unknown model: ${model}`);
  return provider;
}
// New models added by registering, not modifying
```

### Liskov Substitution Principle (LSP)

Subtypes must be substitutable for their base type.

```python
# WRONG - Subclass violates contract
class DocumentExtractor:
    def extract(self, path: str) -> str:
        """Extract text from any document format."""

class ImageExtractor(DocumentExtractor):
    def extract(self, path: str) -> str:
        raise NotImplementedError("Images have no text")  # Violates contract!

# CORRECT - Same interface, different implementation
class DocumentExtractor:
    def extract(self, path: str) -> str:
        raise NotImplementedError()

class PDFExtractor(DocumentExtractor):
    def extract(self, path: str) -> str:
        return extract_pdf(path)

class ImageOCRExtractor(DocumentExtractor):
    def extract(self, path: str) -> str:
        return ocr_extract(path)

# Both work the same way from caller's perspective
```

### Interface Segregation Principle (ISP)

Clients should not depend on interfaces they don't use.

```python
# WRONG - One fat interface
class UserService:
    def create_user(self): pass
    def delete_user(self): pass
    def send_email(self): pass
    def reset_password(self): pass
    def audit_log(self): pass

# Client uses only create_user, but depends on everything
user_service = UserService()

# CORRECT - Segregated interfaces
class UserRepository:
    def create_user(self): pass
    def delete_user(self): pass

class EmailService:
    def send_email(self): pass

class PasswordService:
    def reset_password(self): pass

class AuditService:
    def audit_log(self): pass

# Client depends only on what it uses
user_repo = UserRepository()
```

### Dependency Inversion Principle (DIP)

High-level business logic depends on abstractions, not concrete implementations.

```typescript
// WRONG - Depends on concrete class
class ChatService {
  private llm = new OpenAIProvider();

  async respond(message: string) {
    return this.llm.generate(message);
  }
}

// Changing to Claude requires changing ChatService

// CORRECT - Depends on interface
interface LLMProvider {
  generate(message: string): Promise<string>;
}

class ChatService {
  constructor(private llm: LLMProvider) {}

  async respond(message: string) {
    return this.llm.generate(message);
  }
}

// New provider injected, ChatService unchanged
const openai = new OpenAIProvider();
const chat = new ChatService(openai);

const claude = new ClaudeProvider();
const chat2 = new ChatService(claude);
```

## SOLID Checklist

Before submitting code:

- [ ] **SRP**: Does this class/function have one reason to change?
- [ ] **OCP**: Can I add new behavior without modifying existing code?
- [ ] **LSP**: Can all subtypes substitute for the base type?
- [ ] **ISP**: Does the interface include methods the client doesn't use?
- [ ] **DIP**: Are high-level modules depending on abstractions?

## Anti-Patterns

### Violating SRP - God Classes

```python
# WRONG - One class doing everything
class User:
    def create(self): pass
    def validate_email(self): pass
    def send_password_reset(self): pass
    def log_activity(self): pass
    def update_profile(self): pass
    def delete_user(self): pass
    def generate_report(self): pass

# CORRECT - Separated concerns
class User:
    """User entity only."""
    pass

class UserRepository:
    """Data access."""
    pass

class UserValidator:
    """Validation logic."""
    pass

class UserService:
    """Business logic orchestration."""
    pass

class EmailService:
    """Email operations."""
    pass

class AuditLogger:
    """Activity logging."""
    pass
```

### Violating OCP - Switch Statements

```typescript
// WRONG - Modify switch for every new type
function format(value: any, type: string) {
  switch (type) {
    case "email":
      return value.toLowerCase();
    case "phone":
      return value.replace(/\D/g, "");
    case "zip":
      return value.substring(0, 5);
    // Add new type? Modify function
  }
}

// CORRECT - Registry pattern
const formatters = new Map<string, Formatter>([
  ["email", new EmailFormatter()],
  ["phone", new PhoneFormatter()],
  ["zip", new ZipFormatter()],
]);

function format(value: any, type: string) {
  const formatter = formatters.get(type);
  return formatter ? formatter.format(value) : value;
}
// New types added, function unchanged
```
