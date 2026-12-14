# Project: [PROJECT_NAME]

_Use this when a tool expects `CLAUDE.md`. The shared content should stay in `~/.ai/`._

## Context
At session start, run `~/.ai/bin/ai-context` and read its output. It loads every
pack enabled on this machine and indexes their skills and project notes.

## Project-Specific Context
- Load, if a pack has it: `~/.ai/packs/[pack]/projects/[project].md`

## Skills
Skills from enabled packs are linked into `~/.claude/skills/` by `make bootstrap`
and listed in the `ai-context` bundle.

## Project Commands
```bash
# Setup
make bootstrap  # or: rake bootstrap

# Run locally
make start  # or: rake start

# Test
make test  # or: rake test

# Lint
make lint  # or: rake lint
```

## Notes
- [Add project-specific instructions here]
