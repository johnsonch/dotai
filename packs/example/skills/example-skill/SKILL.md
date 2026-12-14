---
name: example-skill
description: Example skill. Use when the user asks to see how a pack skill works.
---

# Example skill

A skill is a directory with a `SKILL.md`. The `description` above is what the
bundle shows in its skill index, so write it as "what this does, and when to
use it". `make bootstrap` links this directory into `~/.claude/skills` and
`~/.codex/skills`.

Steps:

1. Tell the user this skill came from the `example` pack.
2. Point them at `~/.ai/README.md` to write their own.
