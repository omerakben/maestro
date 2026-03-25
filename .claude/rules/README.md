# Rules Directory

Project engineering standards and principles. These are non-negotiable guardrails for all development work.

## Rules Overview

| Rule                           | Purpose                               | Who        | When                  |
| ------------------------------ | ------------------------------------- | ---------- | --------------------- |
| **01-security.md**             | Secrets, OWASP, input validation      | Everyone   | Before every commit   |
| **02-clean-code.md**           | Simplicity, naming, file size limits  | Developers | While coding          |
| **03-dry.md**                  | Avoid duplication of logic and config | Developers | During refactoring    |
| **04-solid.md**                | SOLID principles for extensibility    | Architects | Code review           |
| **05-git-workflow.md**         | Branch strategy, commit messages      | Everyone   | Every git operation   |
| **06-documentation.md**        | ADRs, session logs, specs             | Leads      | Every session         |
| **07-research-before-code.md** | Three-source verification             | Developers | Before implementation |
| **08-docs-first.md**           | Fetch current library docs            | Developers | Before writing code   |

## Using Rules

Rules are guidelines, not dogma. But they're guidelines for a reason.

### Enforcement

- **High severity** (security, simplicity): Blocking PR checks
- **Medium severity** (documentation, DRY): Pre-commit reminders
- **Low severity** (style, preferences): Linting only

### Customization

Every project is different. Adapt rules for your needs:

1. **Copy relevant rules** to your project
2. **Modify thresholds** (e.g., 20 lines → 30 lines)
3. **Add domain-specific rules** (e.g., compliance frameworks)
4. **Document changes** in your `.claude/README.md`

Example customization:

```markdown
# Project Rules

We follow the MAESTRO base rules with these customizations:

- **Clean Code**: Max 25 lines/function (not 20) due to async patterns
- **Security**: Additional compliance framework (GDPR, not just OWASP)
- **Git**: Branch strategy adapted to monorepo (feature branches allowed)
```

### Creating Custom Rules

Add new rules as needed:

```markdown
# 09-your-domain.md

## Applies to: Your specific context

### Rule 1

...

### Rule 2

...
```

Add to this README with the other rules.

### Enforcement Hooks

Some rules auto-enforce via git hooks or CI:

**Pre-commit (local):**

- Security: No hardcoded secrets
- Clean Code: No console.log left behind
- Git: Commit message format

**PR checks (CI/CD):**

- Documentation: CHANGELOG updated
- Security: Vulnerability scan
- Clean Code: Complexity analysis

**Manual review:**

- SOLID principles (code review)
- Architecture decisions (ADR)

## Rule Philosophy

**Why rules?**

- **Consistency** — Everyone writes code the same way
- **Quality** — Prevent known issues before they happen
- **Speed** — Guidelines reduce decision fatigue
- **Knowledge** — Rules capture lessons learned
- **Onboarding** — New team members follow established patterns

**When to break rules:**

Rarely. But when you do:

1. **Document why** — Add a comment with your reasoning
2. **Create an issue** — Discuss with the team
3. **Update the rule** — If the rule is wrong, fix it

Example:

```python
# This function is 30 lines, exceeding the 20-line limit.
# Reason: Async function with multiple await points plus error handling.
# See issue #456 for discussion on async function length limits.
def fetch_and_process_large_dataset():
    ...
```

## Compliance Checklist

Before pushing code:

- [ ] No hardcoded secrets (Rule 01)
- [ ] Functions under limit (Rule 02)
- [ ] No duplicate logic (Rule 03)
- [ ] SOLID principles applied (Rule 04)
- [ ] Commit message formatted (Rule 05)
- [ ] Documentation updated (Rule 06)
- [ ] Implementation verified against three sources (Rule 07)
- [ ] Library docs fetched and verified (Rule 08)

## FAQ

**Q: Can I ignore a rule?**
A: Rarely. If you think a rule doesn't apply, discuss with your team before breaking it.

**Q: What if the rule conflicts with the spec?**
A: Spec wins. Create an ADR documenting the conflict and update the rule if needed.

**Q: Who enforces these rules?**
A: Everyone. Enforcement is automated (CI) and peer-driven (code review).

**Q: These rules seem strict. Why?**
A: These rules prevent the most common, most expensive mistakes. They compound over time.

## References

- SOLID Principles: https://en.wikipedia.org/wiki/SOLID
- Clean Code by Robert C. Martin
- Code Complete by Steve McConnell
- Pragmatic Programmer by Hunt & Thomas
- OWASP Top 10: https://owasp.org/www-project-top-ten/
