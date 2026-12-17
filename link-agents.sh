#!/usr/bin/env bash
set -euo pipefail

# Links the managed agent config into ~/.agents (the single real hub directory),
# points every agent that reads global instructions at the single AGENTS.md copy
# in this repo, and directory-symlinks each harness's global skills folder to
# ~/.agents/skills.
#
# Architecture:
#   ~/dotfiles/.agents/skills/*  --[per-skill symlinks]-->  ~/.agents/skills/
#   ~/.claude/skills, ~/.gemini/config/skills  --[dir symlink]-->  ~/.agents/skills
#   (Codex, OpenCode, and Pi all read ~/.agents/skills natively.)
#
# Unmanaged/CLI-installed skills in ~/.agents/skills/ are left untouched and
# stay outside this git repo, while remaining visible to every harness.

QUIET=0
if [[ "${1:-}" == "--quiet" || "${1:-}" == "-q" ]]; then
    QUIET=1
fi

log() {
    if [[ "$QUIET" -eq 0 ]]; then
        echo "$@"
    fi
}

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_DIR="$DOTFILES_DIR/.agents"
TARGET="$HOME/.agents"
HUB_SKILLS="$TARGET/skills"

# Ensure git hooks (post-merge, post-rewrite) are active in this repo so future
# pulls automatically refresh symlinks.
if [[ -d "$DOTFILES_DIR/.git" && -d "$DOTFILES_DIR/.githooks" ]]; then
    current_hooks="$(git -C "$DOTFILES_DIR" config --get core.hooksPath 2>/dev/null || true)"
    if [[ "$current_hooks" != ".githooks" ]]; then
        git -C "$DOTFILES_DIR" config core.hooksPath .githooks
        log "Configured git core.hooksPath = .githooks"
    fi
fi

# 1. Link global AGENTS.md / CLAUDE.md instructions
for path in \
    "$TARGET/AGENTS.md" \
    "$HOME/AGENTS.md" \
    "$HOME/.codex/AGENTS.md" \
    "$HOME/.pi/agent/AGENTS.md" \
    "$HOME/.config/opencode/AGENTS.md" \
    "$HOME/.claude/CLAUDE.md"
do
    if [[ -e "$path" && ! -L "$path" ]]; then
        echo "Warning: skipping $path (real file exists, not a symlink)" >&2
        continue
    fi
    mkdir -p "$(dirname "$path")"
    ln -sfn "$AGENTS_DIR/AGENTS.md" "$path"
    log "Linked: $path"
done

# 2. Populate the hub directory (~/.agents/skills) with per-skill symlinks
if [[ -L "$HUB_SKILLS" ]]; then
    echo "Warning: $HUB_SKILLS is a symlink; expected a real hub directory." >&2
    exit 1
fi
mkdir -p "$HUB_SKILLS"

# Prune broken symlinks in the hub that previously pointed into this dotfiles repo
shopt -s nullglob dotglob
for entry in "$HUB_SKILLS"/*; do
    if [[ -L "$entry" && ! -e "$entry" ]]; then
        link_target="$(readlink "$entry")"
        if [[ "$link_target" == "$AGENTS_DIR/skills/"* ]]; then
            rm "$entry"
            log "Pruned stale symlink: $entry"
        fi
    fi
done
shopt -u dotglob

for skill in "$AGENTS_DIR"/skills/*/; do
    name="$(basename "$skill")"
    dest="$HUB_SKILLS/$name"
    if [[ -e "$dest" && ! -L "$dest" ]]; then
        echo "Warning: skipping $dest (real file/dir exists, not overwriting)" >&2
        continue
    fi
    ln -sfn "${skill%/}" "$dest"
    log "Linked: $dest"
done

# 3. Directory-symlink harnesses that don't read ~/.agents/skills natively
#    (Codex, OpenCode, and Pi all discover ~/.agents/skills natively.)
HARNESS_SKILL_DIRS=(
    "$HOME/.claude/skills"
    "$HOME/.gemini/config/skills"
)

# Remove legacy redundant dir symlinks for harnesses that natively read ~/.agents/skills
for legacy_dir in \
    "$HOME/.config/opencode/skills" \
    "$HOME/.pi/agent/skills"
do
    if [[ -L "$legacy_dir" && "$(readlink "$legacy_dir")" == "$HUB_SKILLS" ]]; then
        rm "$legacy_dir"
        log "Removed redundant dir symlink: $legacy_dir"
    fi
done

for dir in "${HARNESS_SKILL_DIRS[@]}"; do
    if [[ -L "$dir" ]]; then
        if [[ "$(readlink "$dir")" == "$HUB_SKILLS" ]]; then
            log "OK (dir symlink): $dir -> $HUB_SKILLS"
            continue
        fi
        ln -sfn "$HUB_SKILLS" "$dir"
        log "Updated dir symlink: $dir -> $HUB_SKILLS"
        continue
    fi

    if [[ -d "$dir" ]]; then
        # Only auto-convert if the directory contains no real (non-symlink) entries
        real_entries=()
        shopt -s nullglob dotglob
        for item in "$dir"/*; do
            if [[ ! -L "$item" ]]; then
                real_entries+=("$(basename "$item")")
            fi
        done
        shopt -u dotglob

        if [[ "${#real_entries[@]}" -gt 0 ]]; then
            echo "Warning: $dir is a real directory with non-symlink entries (${real_entries[*]}). Move them into $HUB_SKILLS and re-run." >&2
            continue
        fi

        # Safe to remove symlink-only entries and convert to a directory symlink
        shopt -s nullglob dotglob
        for item in "$dir"/*; do
            rm "$item"
        done
        shopt -u dotglob
        rmdir "$dir"
    elif [[ -e "$dir" ]]; then
        echo "Warning: skipping $dir (exists and is not a directory/symlink)" >&2
        continue
    fi

    mkdir -p "$(dirname "$dir")"
    ln -sfn "$HUB_SKILLS" "$dir"
    log "Linked dir: $dir -> $HUB_SKILLS"
done
shopt -u nullglob
