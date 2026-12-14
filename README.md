# dotai

A pack-based context framework for AI coding agents (Claude Code, Codex,
Cursor, anything that reads `AGENTS.md`). Clone it to `~/.ai`, fill it with
your own packs, and every agent on every machine starts from the same context.

This repo is only the framework. It ships with one `example` pack so you can
see how it works. Delete that pack and add your own.

## Problem

One context folder grows into a mix of personal notes, employer details,
skills and project notes. Every machine gets all of it, even when only part of
it belongs there. A home server should not carry work cloud accounts, and a
work laptop does not need your finance notes.

## Solution

Content lives in **packs**. Each machine picks which packs to enable. Agents
load one generated bundle instead of a hand-maintained file list.

## Quick start

Fork this repo (or copy it) so your packs live in a repo you control, then clone your copy:

```bash
git clone https://github.com/johnsonch/dotai.git ~/.ai
cd ~/.ai
make context                         # see what agents will load (the example pack)
make new-pack NAME=personal          # scaffold your first pack
cp packs.local.example packs.local   # pick packs for this machine
make bootstrap                       # link AGENTS.md, settings, skills, agents
```

`make bootstrap` does the following:

- links `~/AGENTS.md` to this repo's `AGENTS.md`, which tells agents to run
  `bin/ai-context` at session start. Claude Code and Codex load `~/AGENTS.md`
  in any session under your home directory.
- links `claude/settings.json` and `claude/settings.local.json` into
  `~/.claude/` if they exist here. An existing real file is never overwritten.
- symlinks the skills and agents from enabled packs into `~/.claude/skills`,
  `~/.codex/skills` and `~/.claude/agents`.

`make packs` shows discovered vs enabled packs. `make status` also checks for
broken links. `make clean` removes only the links that point into this repo.

Requirements: bash, make, awk, and standard Unix tools. macOS and Linux both
work.

## Pack format

A pack is a directory under `packs/` with a `PACK.md`. Everything else is
optional and found by convention:

```
packs/<name>/
├── PACK.md                 # Required. Frontmatter + pack-level instructions
├── context/*.md            # Always loaded, in full
├── projects/*.md           # Listed in the bundle; read on demand
├── skills/<skill>/SKILL.md # Indexed in the bundle; linked into ~/.claude and ~/.codex
├── agents/*.md             # Indexed in the bundle; linked into ~/.claude/agents
├── vendor.tsv              # Optional third-party skills to copy in (see below)
└── hooks/                  # Scripts the pack's settings or skills call
```

`PACK.md` frontmatter:

```yaml
---
name: finance
description: One line on what the pack holds and where it is safe to load.
requires: personal          # optional, comma separated; ai-packs warns if missing
---
```

Skills keep the standard format: a `SKILL.md` with single-line `name:` and
`description:` frontmatter. The bundle's skill index is built from that
`description`, so there is no separate table to maintain.

See `packs/example/` for one of each.

## Choosing packs per machine

Selection order, first match wins:

1. `AI_PACKS="personal work"` environment variable
2. `packs.local`, one pack name per line, in load order (gitignored)
3. Every pack under `packs/`, alphabetical

Load order matters in two places: the bundle prints packs in that order, and
when two packs ship a skill or agent with the same name, the first one wins and
`ai-link` reports the conflict.

## Adding a pack

```bash
make new-pack NAME=finance
$EDITOR packs/finance/PACK.md packs/finance/context/budget.md
echo finance >> packs.local
make bootstrap
```

A pack does not have to live in this repo. Anything at `packs/<name>/` with a
`PACK.md` is discovered, so these all work the same way:

- a plain directory committed here
- a symlink to a directory elsewhere (`ln -s ~/src/finance-pack packs/finance`)
- a git submodule (`git submodule add <url> packs/finance`)

Keeping a sensitive pack (an employer pack, for example) in its own private
repo means it is only cloned where it belongs, and lets you publish the rest.

## Third-party skills

A pack can carry skills and agents copied from other GitHub repos. List each
copied path in the pack's `vendor.tsv` (tab separated: `owner/repo`, commit,
source path, destination path in the pack) and run `bin/ai-vendor`:

```bash
bin/ai-vendor coding            # re-copy at the pinned commits
bin/ai-vendor --update coding   # move pins to each repo's latest commit
git diff packs/coding           # review before committing
```

Each source's LICENSE and NOTICE are copied into the pack's `licenses/`.
Read what you vendor: skills are instructions your agents will follow.

## Claude Code settings

Put a shared `claude/settings.json` here if you want the same Claude Code
settings on every machine, and `claude/settings.local.json` (gitignored) for
per-machine overrides. Both are optional. `claude/settings.example.json` is a
starting point.

## Per-project files

`templates/` holds `AGENTS.md`, `CLAUDE.md` and `cursorrules` starters for
individual repos. They point the agent at `~/.ai/bin/ai-context` and at the
project's notes in a pack.

## Referencing files across packs

Write full paths: `~/.ai/packs/personal/context/about.md`. If a pack depends on
another pack, list it in `requires:` so a machine that is missing it gets a
warning instead of a silent gap.

## Design notes

- The bundle loads `context/` in full and only lists `projects/`, `skills/` and
  `agents/`. That keeps session start small as packs grow.
- `ai-link` only removes symlinks that point into this repo, so skills you
  installed another way are left alone. Disabling a pack and running
  `make bootstrap` removes its links.
- Paths assume the repo lives at `~/.ai`. The scripts themselves work from any
  location, but `AGENTS.md` and the templates name `~/.ai/bin/ai-context`.

## License

MIT. See `LICENSE`.
