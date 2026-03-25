# Git Workflow

## Applies to: All git operations in this project

### Branch Structure

Customize this for your team. Common patterns:

```
main (production)
└── staging (pre-production)
    └── develop (active development)
        └── local-dev (your local branch)
```

Or simpler:

```
main (production)
└── develop (all development)
```

Choose one pattern and stick to it.

### Core Rules

1. **Never commit directly to main** — all work goes through PRs
2. **All development on a development branch** (develop, local-dev)
3. **Code review before merge** — one approval minimum
4. **Squash or rebase** to keep history clean
5. **Delete merged branches** to avoid clutter

### Commit Message Format

Follow conventional commits for consistency:

```
<type>(<scope>): <description>

<optional body>
<optional footer>

Examples:
feat(auth): add JWT token refresh
fix(api): handle null user gracefully
docs(readme): update installation steps
refactor(chat): simplify message routing
test(security): add SQL injection test
```

**Types:**

- `feat` — new feature
- `fix` — bug fix
- `docs` — documentation only
- `style` — formatting (no code change)
- `refactor` — code restructure (no behavior change)
- `test` — tests only
- `chore` — build, deps, CI (no code change)
- `perf` — performance improvement

**Scopes** (customize for your project):

- `auth`, `api`, `db`, `ui`, `config`, `docs`, `ci`, etc.

### Pull Request Workflow

1. Create branch from develop: `git checkout -b feature/my-feature`
2. Make commits with clear messages
3. Push: `git push origin feature/my-feature`
4. Open PR with description
5. Await code review (pass tests, style checks)
6. Address feedback
7. Rebase and squash if needed
8. Merge to develop
9. Delete branch

### Rebase vs Merge

Choose one style and use consistently:

**Squash merge (simpler history):**

```bash
git checkout develop
git pull origin develop
git merge --squash feature/my-feature
git commit -m "feat(auth): add JWT refresh"
git push origin develop
```

**Rebase (linear history):**

```bash
git checkout feature/my-feature
git rebase develop
git checkout develop
git merge --ff-only feature/my-feature
git push origin develop
```

### Managing Merge Conflicts

```bash
# See which files conflict
git status

# Edit conflicting files, then:
git add .
git rebase --continue

# Or abort and restart
git rebase --abort
```

### Keeping Your Branch Up to Date

```bash
# Fetch latest
git fetch origin

# Rebase onto develop (keeps history clean)
git rebase origin/develop

# Or merge (creates merge commit)
git merge origin/develop
```

### Releasing to Production

```bash
# 1. Ensure develop is tested and ready
git checkout develop
git pull origin develop

# 2. Create release branch
git checkout -b release/v1.0.0

# 3. Update version numbers and CHANGELOG
# (commit these changes)

# 4. Merge to main
git checkout main
git merge release/v1.0.0

# 5. Tag release
git tag -a v1.0.0 -m "Release v1.0.0"

# 6. Push
git push origin main
git push origin --tags

# 7. Merge back to develop
git checkout develop
git merge main
git push origin develop

# 8. Delete release branch
git branch -d release/v1.0.0
```

### Configurable Workflow

Create `.claude/GIT_WORKFLOW.json`:

```json
{
  "main_branch": "main",
  "development_branch": "develop",
  "branch_prefix": "feature/",
  "require_pull_request": true,
  "require_code_review": true,
  "auto_delete_merged_branches": true,
  "squash_commits": true,
  "commit_message_format": "conventional",
  "protected_branches": ["main", "staging"],
  "branch_naming_pattern": "^(feature|fix|docs|refactor|test|chore)\\/"
}
```

### Pre-Commit Hooks

Use git hooks to enforce standards:

`.git/hooks/pre-commit`:

```bash
#!/bin/bash
# Prevent commits with secrets
git diff --cached | grep -E "password=|api_key=|secret=" && exit 1

# Prevent commits with console.log
git diff --cached | grep "console.log" && exit 1

exit 0
```

### Common Workflows

**Feature Development:**

```bash
git checkout -b feature/user-auth
# ... make changes ...
git commit -m "feat(auth): add JWT token support"
git push origin feature/user-auth
# Open PR on GitHub
```

**Bug Fix:**

```bash
git checkout -b fix/null-pointer-bug
# ... fix and test ...
git commit -m "fix(api): handle null user in response"
git push origin fix/null-pointer-bug
# Open PR on GitHub
```

**Hotfix to Production:**

```bash
git checkout main
git pull origin main
git checkout -b hotfix/critical-security
# ... fix critical bug ...
git commit -m "fix: prevent SQL injection in search"
git push origin hotfix/critical-security
# Open PR to main
# After merge, merge main back to develop
```

### Branch Naming Conventions

```
feature/user-authentication
fix/null-pointer-crash
docs/api-endpoints
refactor/chat-service
test/auth-flow
chore/upgrade-dependencies
```

**Pattern:** `<type>/<description>`

Keep descriptions short and descriptive.

### When to Use Feature Branches

Always use branches for:

- New features
- Bug fixes
- Refactoring
- Documentation updates
- Experimental changes

Never commit directly to main/develop.

### Resetting Your Branch

```bash
# Undo last commit (keep changes)
git reset --soft HEAD~1

# Undo last commit (discard changes)
git reset --hard HEAD~1

# Undo unpushed commits
git reset --hard origin/develop
```

**Caution:** `reset --hard` is destructive and cannot be undone.
