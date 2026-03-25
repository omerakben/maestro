# Setting up Gemini + Copilot as GitHub PR reviewers

MAESTRO uses four AI models for cross-verification. Claude Opus does the planning and coding. Codex (GPT-5.3) does independent code review. Gemini and Copilot provide additional review layers directly on GitHub PRs.

## GitHub Copilot code review

Copilot code review is built into GitHub and available on Team and Enterprise plans.

### Enable it

1. Go to your repository → Settings → Code review
2. Under "GitHub Copilot code review", enable "Automatic code review"
3. Copilot will now automatically review every PR

### What it checks

- Security vulnerabilities
- Bug patterns
- Performance issues
- Code style consistency
- Best practices for your language/framework

### Configure review scope

Create `.github/copilot-review-config.yml` in your repo:

```yaml
# .github/copilot-review-config.yml
review:
  auto_review: true
  paths:
    include:
      - "src/**"
      - "lib/**"
      - "app/**"
    exclude:
      - "**/*.test.*"
      - "**/*.spec.*"
      - "docs/**"
```

## Google Gemini code review

Gemini Code Assist is available as a GitHub App.

### Install it

1. Go to: <https://github.com/apps/gemini-code-assist>
2. Click "Install" and select your repository
3. Gemini will automatically review PRs once installed

### What it checks

- Code correctness
- Potential bugs
- Documentation quality
- Test coverage suggestions
- Architecture feedback

### Configure it

Create `.gemini/config.yml` in your repo:

```yaml
# .gemini/config.yml
reviews:
  auto_review: true
  language_hints:
    - typescript
    - python
  review_style: thorough
```

## How MAESTRO uses these reviews

The orchestrator's `/session-start` command includes a PR Review Gate (Phase 0). Before planning new work, it checks:

1. Are there open PRs?
2. Have Gemini and Copilot reviewed them?
3. Are there unresolved review comments?

If reviews have requested changes, the orchestrator addresses them before starting a new cycle. This creates a feedback loop:

```
/session-end opens PR
  → Copilot reviews automatically
  → Gemini reviews automatically
  → Next /session-start reads review comments
  → /session-implement addresses feedback
  → /session-end updates PR
  → Reviews pass
  → PR merged
```

## Cost

- **GitHub Copilot code review**: Included with GitHub Copilot subscription ($10-39/user/month)
- **Gemini Code Assist**: Free tier available (limited reviews/month), paid tiers for more
- Both are optional — MAESTRO works without them, but cross-AI review catches more issues

## Troubleshooting

**Copilot not reviewing**: Check that your GitHub plan includes Copilot code review. Free/individual plans may not have it.

**Gemini not reviewing**: Make sure the GitHub App is installed on the specific repository, not just the organization.

**Reviews too slow**: Both services queue reviews. Large PRs (500+ lines) take longer. MAESTRO's 15-minute code-review-wait window accounts for this.
