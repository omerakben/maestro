# Security Rules

## Applies to: All code in this project

### Core Principle

**Never commit secrets. Never trust unvalidated input. Never expose internal details.**

### Hardcoded Secrets (BLOCKING)

NEVER hardcode credentials in source code. This includes:

- API keys, tokens, and credentials
- Database passwords and connection strings
- OAuth secrets and private keys
- Encryption keys and salts
- SSH keys and certificates

All secrets go in environment variables via `.env.local` (never committed).

```python
# WRONG
API_KEY = "sk-abc123xyz"
db_password = "admin123"

# CORRECT
import os
API_KEY = os.getenv("API_KEY")
db_password = os.getenv("DATABASE_PASSWORD")
```

### Input Validation (BLOCKING)

All external input is untrusted. Validate everything:

- URL parameters
- Form submissions
- API request bodies
- File uploads
- Headers and cookies

```typescript
// WRONG - No validation
app.post("/api/users", (req, res) => {
  const user = User.create(req.body);
  res.json(user);
});

// CORRECT - Validate with schema
app.post("/api/users", (req, res) => {
  const validated = userCreateSchema.parse(req.body);
  const user = User.create(validated);
  res.json(user);
});
```

### OWASP Top 10 (2024)

Your code must not violate these categories:

1. **Broken Access Control** — Role/permission checks required on every endpoint
2. **Cryptographic Failures** — Sensitive data encrypted at rest and in transit
3. **Injection** — Parameterized queries, no raw SQL
4. **Insecure Design** — Threat modeling done before implementation
5. **Security Misconfiguration** — No defaults, explicit security settings
6. **Vulnerable Components** — Dependencies kept current, CVEs monitored
7. **Authentication Failures** — Strong password policies, session security
8. **Software/Data Integrity** — Code signed, dependencies verified
9. **Logging/Monitoring Failures** — Security events logged, alerts configured
10. **SSRF** — Server requests validated, no arbitrary URL following

### Dependency Security

- Keep dependencies current (automated updates)
- Run `npm audit` / `pip audit` regularly
- Review dependency security advisories
- Remove unused dependencies
- Verify package integrity (checksums, signatures)

### HTTPS/TLS Everywhere

- All communication over HTTPS/TLS
- HSTS headers enabled (min 31536000 seconds)
- Certificate pinning for critical APIs
- No mixed HTTP/HTTPS content

### Cookie Security

- HttpOnly flag set (prevents XSS access)
- Secure flag set (HTTPS only)
- SameSite=Strict or Lax (prevent CSRF)
- Appropriate expiration set
- No sensitive data in cookies

### CORS Configuration

```javascript
// WRONG
cors({ origin: "*" });

// CORRECT - Explicit whitelist
cors({
  origin: ["https://example.com", "https://app.example.com"],
  credentials: true,
  methods: ["GET", "POST", "PUT"],
  allowedHeaders: ["Content-Type", "Authorization"],
});
```

### Error Handling

Never expose internal details in error messages:

```typescript
// WRONG - Exposes internals
catch (e) {
  res.status(500).json({
    error: e.message,
    stack: e.stack,
    query: "SELECT * FROM users WHERE..."
  });
}

// CORRECT - Generic, logged internally
catch (e) {
  logger.error("User creation failed", { error: e, userId: req.user.id });
  res.status(500).json({ error: "An error occurred" });
}
```

### PII Protection

- No PII (email, phone, SSN, credit card) in logs
- No PII in error messages
- No PII in metrics/analytics (if possible)
- Encrypt PII at rest
- Hash PII for lookups (salted, strong hash)

### Authentication

- No passwords in URL parameters
- No sessions in query strings
- Implement logout (clear session)
- Validate session/JWT on every request
- Refresh tokens periodically
- Logout on auth changes

### Rate Limiting

Implement rate limiting to prevent brute force and DoS:

```typescript
import rateLimit from "express-rate-limit";

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: "Too many requests"
});

app.post("/api/login", limiter, (req, res) => { ... });
```

### Security Headers

Set these headers on all responses:

```
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-XSS-Protection: 1; mode=block
Strict-Transport-Security: max-age=31536000; includeSubDomains
Content-Security-Policy: default-src 'self'
Referrer-Policy: strict-origin-when-cross-origin
```

### Configurable Security Thresholds

Create `.claude/SECURITY_CONFIG.json`:

```json
{
  "required_checks": [
    "no_hardcoded_secrets",
    "https_enforced",
    "cors_restricted",
    "rate_limiting",
    "input_validation"
  ],
  "owasp_strict": true,
  "dependency_audit": {
    "enabled": true,
    "fail_on_severity": "HIGH",
    "auto_update": false
  },
  "pii_detection": {
    "enabled": true,
    "patterns": ["ssn", "credit_card", "phone"]
  }
}
```

## Enforcement

All PRs must pass security audit before merge. Blocking violations cannot be approved.
