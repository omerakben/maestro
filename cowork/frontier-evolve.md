# Frontier Evolve — Cowork scheduled task

## Description

Keep your Claude Code setup current by scanning Anthropic's documentation, release notes, changelogs, and GitHub repos for updates. Apply discovered changes to CLAUDE.md, settings, MCP servers, and skills.

## Repeats

Every day (recommended: morning).

## Setup

This uses the `frontier-evolve` skill that ships with Claude Code Cowork. If you have the skill installed, it runs automatically.

The skill checks:

- Claude Code release notes and changelogs
- Anthropic API documentation for model changes
- GitHub repos (anthropics/claude-code, anthropics/skills, etc.)
- New MCP servers and plugins

When it finds changes, it updates:

- CLAUDE.md (model reference table, version numbers, new features)
- settings.json (new configuration options)
- Memory files (lessons-learned if something was deprecated)

## Integration with MAESTRO

The frontier-evolve task runs independently of the orchestrator. It keeps the environment current so that orchestrator sessions always use the latest Claude Code features and correct model IDs.

If frontier-evolve discovers a breaking change (model retired, API signature changed), it logs it to `memory/lessons-learned.md` so the next `/session-start` picks it up during context loading.
