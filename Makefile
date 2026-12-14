.PHONY: bootstrap clean status packs context new-pack

# The repo root, wherever it is cloned (normally ~/.ai).
AI_DIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
CLAUDE_DIR := $(HOME)/.claude
CODEX_DIR := $(HOME)/.codex

bootstrap:
	@echo "Bootstrapping AI agent configuration from $(AI_DIR)..."

	@ln -sf $(AI_DIR)/AGENTS.md $(HOME)/AGENTS.md
	@echo "✓ Linked AGENTS.md to ~/AGENTS.md"

	@mkdir -p $(CLAUDE_DIR)
	@# Settings files: link only the ones this repo has, and only replace
	@# missing files or existing symlinks, never a real file
	@for f in settings.json settings.local.json; do \
		[ -f $(AI_DIR)/claude/$$f ] || continue; \
		if [ ! -e $(CLAUDE_DIR)/$$f ] || [ -L $(CLAUDE_DIR)/$$f ]; then \
			ln -sf $(AI_DIR)/claude/$$f $(CLAUDE_DIR)/$$f; \
			echo "✓ Linked $$f"; \
		else \
			echo "⚠ $(CLAUDE_DIR)/$$f exists and is not a symlink, skipping"; \
		fi; \
	done

	@# Skills and agents from enabled packs (see packs.local)
	@AI_DIR=$(AI_DIR) CLAUDE_DIR=$(CLAUDE_DIR) CODEX_DIR=$(CODEX_DIR) $(AI_DIR)/bin/ai-link

	@echo ""
	@echo "Bootstrap complete! Enabled packs: $$($(AI_DIR)/bin/ai-packs --names | paste -sd, -)"

clean:
	@echo "Removing symlinks..."
	@AI_DIR=$(AI_DIR) CLAUDE_DIR=$(CLAUDE_DIR) CODEX_DIR=$(CODEX_DIR) $(AI_DIR)/bin/ai-link --unlink
	@[ -L $(HOME)/AGENTS.md ] && rm -f $(HOME)/AGENTS.md || true
	@for f in settings.json settings.local.json; do \
		case "$$(readlink $(CLAUDE_DIR)/$$f 2>/dev/null)" in $(AI_DIR)/*) rm -f $(CLAUDE_DIR)/$$f;; esac; \
	done
	@echo "Clean complete."

packs:
	@echo "Discovered packs:"
	@$(AI_DIR)/bin/ai-packs --all --names | sed 's/^/  /'
	@echo "Enabled on this machine:"
	@$(AI_DIR)/bin/ai-packs --names | sed 's/^/  /'

context:
	@$(AI_DIR)/bin/ai-context

# Scaffold a pack: make new-pack NAME=finance
new-pack:
	@[ -n "$(NAME)" ] || { echo "usage: make new-pack NAME=<pack>"; exit 2; }
	@[ ! -e $(AI_DIR)/packs/$(NAME) ] || { echo "packs/$(NAME) already exists"; exit 1; }
	@mkdir -p $(AI_DIR)/packs/$(NAME)/context
	@printf -- '---\nname: %s\ndescription: TODO one line on what this pack holds and where it is safe to load.\n---\n\n# %s\n\nInstructions that apply whenever this pack is loaded.\n' "$(NAME)" "$(NAME)" > $(AI_DIR)/packs/$(NAME)/PACK.md
	@echo "✓ Created packs/$(NAME). Edit PACK.md, add context/*.md, then add '$(NAME)' to packs.local"

status: packs
	@echo ""
	@for f in $(HOME)/AGENTS.md $(CLAUDE_DIR)/settings.json $(CLAUDE_DIR)/settings.local.json; do \
		printf '%s -> %s\n' "$$f" "$$(readlink $$f 2>/dev/null || echo 'not linked')"; \
	done
	@echo ""
	@for d in $(CLAUDE_DIR)/skills $(CODEX_DIR)/skills $(CLAUDE_DIR)/agents; do \
		total=0; ours=0; broken=0; \
		for l in $$d/*; do \
			[ -L "$$l" ] || continue; total=$$((total+1)); \
			case "$$(readlink $$l)" in $(AI_DIR)/*) ours=$$((ours+1)); [ -e "$$l" ] || broken=$$((broken+1));; esac; \
		done; \
		echo "$$d: $$ours links into this repo ($$broken broken), $$total symlinks total"; \
	done
