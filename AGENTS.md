# Agent Context

## Startup Instructions

**On every new conversation, load the context bundle:**

```bash
~/.ai/bin/ai-context
```

Read its full output before doing anything else. It contains the context for
every pack enabled on this machine, plus an index of the skills, agent personas
and project notes each pack provides. When a task matches a skill or project,
read that file from the path listed in the bundle.

Which packs are enabled differs per machine, so do not assume a pack exists
unless it appears in the bundle.

---

## How this repo is organized

`~/.ai` is a pack-based context framework. Content lives in packs; the root
holds only the framework.

```
~/.ai/
├── AGENTS.md          # This file. Entry point for every agent
├── bin/
│   ├── ai-context     # Prints the context bundle for enabled packs
│   ├── ai-packs       # Lists enabled packs
│   ├── ai-link        # Links pack skills/agents into ~/.claude and ~/.codex
│   └── ai-vendor      # Copies third-party skills into packs at pinned commits
├── packs/             # One directory per pack (see README.md)
├── packs.local        # Per-machine pack selection (gitignored)
├── claude/            # Optional Claude Code settings, linked into ~/.claude
└── templates/         # Templates for per-project agent files
```

See `~/.ai/README.md` for the pack format and how to add a pack.
