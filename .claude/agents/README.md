# Agents Directory

Specialized Claude agents for code review, quality assurance, and compliance checking. Each agent is a standalone skill that can be invoked during development and before shipping.

## Agent Overview

| Agent                      | Purpose                                                           | When to Use                        |
| -------------------------- | ----------------------------------------------------------------- | ---------------------------------- |
| **compliance-detector.md** | Compliance framework scanning (FERPA, HIPAA, GDPR, SOC2, PCI-DSS) | After code touching sensitive data |
| **security-auditor.md**    | Secrets, OWASP Top 10, and vulnerability scanning                 | Before any commit                  |
| **release-readiness.md**   | Full quality gate validation                                      | Before shipping to production      |
| **research-validator.md**  | Three-source verification of implementation approaches            | Before writing code                |
| **code-simplicity.md**     | Complexity detection and simplification                           | After significant code             |

## Using Agents

Each agent has a frontmatter header defining how to invoke it:

```yaml
---
name: Agent Name
description: What it does
model: opus
tools:
  - Read
  - Grep
  - Glob
  - Bash
---
```

To invoke an agent, reference it by name in your prompt:

```
Run the Security Auditor agent on src/api/auth.ts
Run the Code Simplicity Guardian on the Chat service
Check GDPR compliance using the Compliance Detector
```

## Customization

Each agent supports configuration. Common approaches:

### 1. Project-Level Config

Create a `.claude/AGENT_CONFIG.json`:

```json
{
  "compliance": {
    "active_framework": "GDPR",
    "scope_field": "org_id"
  },
  "security": {
    "min_severity": "MEDIUM",
    "check_dependencies": true
  },
  "release": {
    "min_coverage": 85,
    "blocking_gates": ["tests", "docs", "security"]
  }
}
```

### 2. Rule Files

Update `.claude/rules/01-security.md` to define:

- Your compliance frameworks
- Security standards
- Code quality thresholds
- Release gates

### 3. Environment Variables

Agents can read context from `.env`:

```bash
COMPLIANCE_FRAMEWORK=HIPAA
SECURITY_MIN_SEVERITY=HIGH
CODE_COVERAGE_MIN=80
```

## Creating New Agents

To add a custom agent:

1. Create a new `.md` file in this directory
2. Start with frontmatter (name, description, model, tools)
3. Define your scanning logic with clear sections
4. Specify output format
5. Document customization approach
6. Add to README.md table

Template:

```markdown
---
name: My Custom Agent
description: What this agent does
model: opus
tools:
  - Read
  - Grep
  - Glob
---

# My Custom Agent

## Your Logic Here

### Scan Category 1

- Check X
- Check Y

## Output Format
```

## Results

### Critical Issues

...

```

```

## Agent Workflow Integration

Recommended agent usage in the development lifecycle:

```
┌─ Research Validator (before coding)
│
├─ Code Simplicity (after implementation)
├─ Security Auditor (before commit)
├─ Compliance Detector (if sensitive data)
│
└─ Release Readiness (before production)
```

## Running Agents at Scale

For CI/CD pipelines, create agent invocation scripts:

```bash
#!/bin/bash
# run_agents_pre_commit.sh

echo "Running Security Auditor..."
# Invoke agent logic

echo "Running Code Simplicity..."
# Invoke agent logic

echo "Running Compliance Detector..."
# Invoke agent logic
```

## Tips for Best Results

1. **Be specific** — Tell agents which files/domains to check
2. **Provide context** — Reference specs, requirements, or architecture docs
3. **Review output carefully** — Agents flag potential issues, not definitive problems
4. **Customize thresholds** — Adjust for your team's standards
5. **Document findings** — Use agent output to improve processes

## Maintenance

- Update agents quarterly to reflect new security issues
- Add new agents as compliance needs evolve
- Retire agents that become obsolete
- Document changes in version history
