# Project: [PROJECT_NAME]

_Use this for Codex or any agent that reads `AGENTS.md`._

## Shared Context
At session start, run `~/.ai/bin/ai-context` and read its output. It loads every
pack enabled on this machine and indexes their skills and project notes.

Project-specific context, if a pack has it: `~/.ai/packs/[pack]/projects/[project].md`

## Project Structure
[Describe the project structure here]

## Key Commands
```bash
# Setup
make bootstrap

# Run
make start

# Test
make test

# Deploy
make deploy:staging
```

## Skills
The `ai-context` bundle lists every available skill with its path. Read a
skill's `SKILL.md` when the task matches it.

## Conventions
- Follow the standards in the loaded packs
- [Add project-specific conventions here]

## Notes
[Add project-specific notes here]
