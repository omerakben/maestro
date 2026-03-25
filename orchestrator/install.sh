#!/usr/bin/env bash
###############################################################################
#  Install the MAESTRO Orchestrator into your project
#
#  Generalized setup wizard for any project using autonomous Claude Code
###############################################################################
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "═══════════════════════════════════════════════════"
echo "  MAESTRO Orchestrator — Installation"
echo "═══════════════════════════════════════════════════"
echo ""

# 1. Collect project information
echo "[1/7] Project Setup"
echo ""
if [ -z "${MAESTRO_PROJECT_DIR:-}" ]; then
  read -p "  Enter your project directory (absolute path): " PROJECT_DIR
else
  PROJECT_DIR="${MAESTRO_PROJECT_DIR}"
  echo "  Using MAESTRO_PROJECT_DIR: $PROJECT_DIR"
fi

if [ ! -d "$PROJECT_DIR" ]; then
  echo "  !! Directory not found: $PROJECT_DIR"
  exit 1
fi

read -p "  Project name (for notifications) [MAESTRO]: " PROJECT_NAME
PROJECT_NAME="${PROJECT_NAME:-MAESTRO}"

ORCH_DIR="${PROJECT_DIR}/.claude/orchestrator"

# 2. Get iMessage recipient (optional)
echo ""
echo "[2/7] Notifications"
echo ""
read -p "  iMessage recipient (email, or press Enter to skip): " IMESSAGE_TO
IMESSAGE_TO="${IMESSAGE_TO:-}"

# 3. Create directory structure
echo ""
echo "[3/7] Creating directories..."
mkdir -p "${ORCH_DIR}/logs"
mkdir -p "${PROJECT_DIR}/.claude/commands"
mkdir -p "${PROJECT_DIR}/.claude/agents"
mkdir -p "${PROJECT_DIR}/.claude/skills"
mkdir -p "${PROJECT_DIR}/.claude/rules"
mkdir -p "${PROJECT_DIR}/.claude/memory"
mkdir -p "${PROJECT_DIR}/.claude/sessions"
echo "  ✓ Created .claude/ directory structure"

# 4. Install orchestrator files
echo ""
echo "[4/7] Installing orchestrator scripts..."
cp "${SCRIPT_DIR}/orchestrator.sh" "${ORCH_DIR}/orchestrator.sh"
cp "${SCRIPT_DIR}/start.sh"        "${ORCH_DIR}/start.sh"
chmod +x "${ORCH_DIR}/orchestrator.sh"
chmod +x "${ORCH_DIR}/start.sh"
echo "  ✓ orchestrator.sh installed"
echo "  ✓ start.sh installed"

# 5. Create command stubs if they don't exist
echo ""
echo "[5/7] Checking slash commands..."
for cmd in session-start session-implement session-end; do
  CMD_FILE="${PROJECT_DIR}/.claude/commands/${cmd}.md"
  if [ ! -f "$CMD_FILE" ]; then
    cat > "$CMD_FILE" <<'STUB'
# Placeholder: Replace with your actual command content

This is a placeholder for the slash command implementation.

## What This Command Should Do

- Read relevant context
- Execute the phase logic
- Output results
- Signal interventions if needed

## Intervention Signals

If this command needs human help, create the intervention file:

```bash
echo "Your reason here" > .claude/orchestrator/NEEDS_INTERVENTION
```

The orchestrator will pause and notify you.
STUB
    echo "  ! ${cmd}.md created (placeholder)"
  else
    echo "  ✓ ${cmd}.md already exists"
  fi
done

# 6. Initialize memory files
echo ""
echo "[6/7] Initializing memory files..."
if [ ! -f "${PROJECT_DIR}/.claude/memory/project-context.md" ]; then
  cat > "${PROJECT_DIR}/.claude/memory/project-context.md" <<'MEMORY'
# Project Context

This file stores project-level context for sessions.

## Project Overview

- Name: MAESTRO Project
- Started: (date)
- Current Phase: Setup

## Key Decision Points

(Document important architectural or process decisions here)

## Team Awareness

(Async knowledge for team members checking in)
MEMORY
  echo "  ✓ project-context.md created"
else
  echo "  ✓ project-context.md already exists"
fi

if [ ! -f "${PROJECT_DIR}/.claude/memory/session-log.md" ]; then
  cat > "${PROJECT_DIR}/.claude/memory/session-log.md" <<'SESSIONLOG'
# Session Log

Historical record of all orchestrator cycles.

## Format

Each entry: Date | Cycle | Phase | Status | Notes

## Entries

(Sessions recorded here by orchestrator)
SESSIONLOG
  echo "  ✓ session-log.md created"
else
  echo "  ✓ session-log.md already exists"
fi

if [ ! -f "${PROJECT_DIR}/.claude/memory/lessons-learned.md" ]; then
  cat > "${PROJECT_DIR}/.claude/memory/lessons-learned.md" <<'LESSONS'
# Lessons Learned

Gotchas, bugs, and hard-won knowledge.

## Documentation

- Always fetch library docs from Context7 before coding
- Verify API signatures against current versions

## Common Issues

(Record issues and solutions here)

## Dependencies

(Note volatile dependencies that need monitoring)
LESSONS
  echo "  ✓ lessons-learned.md created"
else
  echo "  ✓ lessons-learned.md already exists"
fi

# 7. Create first session folder
echo ""
echo "[7/7] Creating session structure..."
SESSION_DIR="${PROJECT_DIR}/.claude/sessions/Session_$(date '+%b_%d_%Y_01')"
mkdir -p "$SESSION_DIR"
touch "${SESSION_DIR}/START.md"
touch "${SESSION_DIR}/IMPLEMENT.md"
touch "${SESSION_DIR}/END.md"
echo "  ✓ First session folder created"

# 8. Update .gitignore
if [ -f "${PROJECT_DIR}/.gitignore" ]; then
  if ! grep -q '.claude/orchestrator' "${PROJECT_DIR}/.gitignore" 2>/dev/null; then
    echo "" >> "${PROJECT_DIR}/.gitignore"
    cat >> "${PROJECT_DIR}/.gitignore" <<'GITIGNORE'
# Autonomous orchestrator (local runtime files)
.claude/orchestrator/logs/
.claude/orchestrator/state.json
.claude/orchestrator/orchestrator.lock
.claude/orchestrator/PAUSE
.claude/orchestrator/STOP
.claude/orchestrator/NEEDS_INTERVENTION
.claude/orchestrator/heartbeat
GITIGNORE
    echo "  ✓ Updated .gitignore"
  fi
fi

# 9. Create .claudeignore to prevent Claude from reading orchestrator code
if [ ! -f "${PROJECT_DIR}/.claudeignore" ]; then
  cat > "${PROJECT_DIR}/.claudeignore" <<'CLAUDEIGNORE'
# Prevent Claude Code from reading orchestrator internals
.claude/orchestrator/
CLAUDEIGNORE
  echo "  ✓ Created .claudeignore"
fi

# 10. Create .env.example
if [ ! -f "${PROJECT_DIR}/.env.example" ]; then
  cat > "${PROJECT_DIR}/.env.example" <<'ENVEXAMPLE'
# MAESTRO Orchestrator Configuration
MAESTRO_PROJECT_DIR=/path/to/your/project
MAESTRO_IMESSAGE_TO=your@email.com
MAESTRO_PROJECT_NAME=MAESTRO
MAESTRO_SESSION_NAME=maestro-orchestrator

# API Keys (if not using Max subscription)
ANTHROPIC_API_KEY=sk-ant-...
OPENAI_API_KEY=sk-...
GITHUB_TOKEN=ghp_...
ENVEXAMPLE
  echo "  ✓ Created .env.example"
fi

# 11. Ask about launchd (macOS only)
echo ""
echo "[8/7] LaunchAgent setup..."
if [ "$(uname)" = "Darwin" ]; then
  read -p "  Install launchd agent for auto-start on login? [y/N] " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    if [ -f "${SCRIPT_DIR}/com.maestro.plist" ]; then
      # Update plist with user's paths
      PLIST_DEST="${HOME}/Library/LaunchAgents/com.maestro.plist"
      cp "${SCRIPT_DIR}/com.maestro.plist" "$PLIST_DEST"

      # Try to update paths (platform-specific)
      if command -v sed &>/dev/null; then
        if [ "$(uname)" = "Darwin" ]; then
          # macOS sed
          sed -i '' "s|MAESTRO_PROJECT_DIR_PLACEHOLDER|${PROJECT_DIR}|g" "$PLIST_DEST" 2>/dev/null || true
          sed -i '' "s|MAESTRO_IMESSAGE_PLACEHOLDER|${IMESSAGE_TO}|g" "$PLIST_DEST" 2>/dev/null || true
        fi
      fi

      echo "  ✓ Plist copied to ~/Library/LaunchAgents/"
      echo "     Load:   launchctl load ~/Library/LaunchAgents/com.maestro.plist"
      echo "     Unload: launchctl unload ~/Library/LaunchAgents/com.maestro.plist"
    else
      echo "  !! com.maestro.plist not found in script directory"
    fi
  fi
else
  echo "  (LaunchAgent is macOS only)"
fi

# 12. Verify prerequisites
echo ""
echo "[Final] Checking prerequisites..."
CHECKS_OK=true

if command -v claude &>/dev/null; then
  echo "  ✓ claude CLI found: $(which claude)"
else
  echo "  ✗ claude CLI not found — install Claude Code first"
  CHECKS_OK=false
fi

if command -v node &>/dev/null; then
  echo "  ✓ Node.js: $(node --version)"
else
  echo "  ✗ Node.js not found"
  CHECKS_OK=false
fi

if command -v python3 &>/dev/null; then
  echo "  ✓ Python3: $(python3 --version 2>&1)"
else
  echo "  ✗ Python3 not found (needed for state management)"
  CHECKS_OK=false
fi

if command -v gh &>/dev/null; then
  echo "  ✓ GitHub CLI: $(which gh)"
  if gh auth status &>/dev/null 2>&1; then
    echo "  ✓ GitHub CLI: authenticated"
  else
    echo "  ~ GitHub CLI: not authenticated (run: gh auth login)"
  fi
else
  echo "  ~ GitHub CLI not found (optional, for PR status)"
fi

if command -v tmux &>/dev/null; then
  echo "  ✓ tmux: $(tmux -V)"
else
  echo "  ~ tmux not found — install with: brew install tmux"
fi

# Check timeout availability
if command -v timeout &>/dev/null; then
  echo "  ✓ timeout: available (GNU coreutils)"
elif command -v gtimeout &>/dev/null; then
  echo "  ✓ gtimeout: available (will be used as timeout)"
else
  echo "  ~ timeout/gtimeout not found — using pure-bash fallback"
  echo "     For better reliability: brew install coreutils"
fi

echo ""
echo "═══════════════════════════════════════════════════"
if $CHECKS_OK; then
  echo "  Installation complete!"
else
  echo "  Installation complete (with warnings above)"
fi
echo ""
echo "  Configuration file:"
echo "    ${PROJECT_DIR}/.env.example"
echo ""
echo "  Quick start:"
echo "    export MAESTRO_PROJECT_DIR=\"${PROJECT_DIR}\""
if [ -n "$IMESSAGE_TO" ]; then
  echo "    export MAESTRO_IMESSAGE_TO=\"${IMESSAGE_TO}\""
fi
echo "    cd ${PROJECT_DIR}"
echo "    ./.claude/orchestrator/start.sh           # Launch in tmux"
echo "    ./.claude/orchestrator/start.sh status     # Check status"
echo "    ./.claude/orchestrator/start.sh logs       # Watch logs"
echo ""
echo "  Control:"
echo "    touch ${ORCH_DIR}/PAUSE     # Pause after current phase"
echo "    rm    ${ORCH_DIR}/PAUSE     # Resume"
echo "    touch ${ORCH_DIR}/STOP      # Stop permanently"
echo "    ${ORCH_DIR}/start.sh stop   # Graceful shutdown"
echo ""
echo "  Dry run first (recommended):"
echo "    ${ORCH_DIR}/orchestrator.sh --dry-run"
echo "═══════════════════════════════════════════════════"
