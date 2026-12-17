#!/usr/bin/env bash
set -euo pipefail

# Install or update a skill from GitHub or skills.sh into ~/dotfiles/.agents/skills/,
# refresh symlinks, commit, and push.
#
# Usage:
#   add-skill.sh https://www.skills.sh/<owner>/<repo>/<skill> [--no-push]
#   add-skill.sh <owner>/<repo> <skill> [--no-push]

usage() {
    echo "Usage:" >&2
    echo "  $(basename "$0") https://www.skills.sh/<owner>/<repo>/<skill> [--no-push]" >&2
    echo "  $(basename "$0") <owner>/<repo> <skill> [--no-push]" >&2
    exit 1
}

NO_PUSH=0
ARGS=()
for arg in "$@"; do
    case "$arg" in
        --no-push) NO_PUSH=1 ;;
        -h|--help) usage ;;
        *) ARGS+=("$arg") ;;
    esac
done

REPO=""
SKILL=""

if [[ "${#ARGS[@]}" -eq 1 && "${ARGS[0]}" =~ ^https?://(www\.)?skills\.sh/([^/]+/[^/]+)/([^/?#]+) ]]; then
    REPO="${BASH_REMATCH[2]}"
    SKILL="${BASH_REMATCH[3]}"
elif [[ "${#ARGS[@]}" -eq 2 ]]; then
    REPO="${ARGS[0]#https://github.com/}"
    REPO="${REPO%.git}"
    SKILL="${ARGS[1]}"
else
    usage
fi

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST_DIR="$DOTFILES_DIR/.agents/skills/$SKILL"
IS_UPDATE=0
[[ -d "$DEST_DIR" ]] && IS_UPDATE=1

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Fetching $SKILL from github.com/$REPO..."
git clone --quiet --depth 1 --filter=blob:none --sparse "https://github.com/$REPO.git" "$TMP_DIR/repo"

# Find matching <skill>/SKILL.md path (preferring a path under */skills/<skill>/SKILL.md)
MATCHES="$(git -C "$TMP_DIR/repo" ls-tree -r --name-only HEAD | grep -E "(^|/)${SKILL}/SKILL\.md$" || true)"
if [[ -z "$MATCHES" ]]; then
    echo "Error: could not find ${SKILL}/SKILL.md in github.com/${REPO}" >&2
    exit 1
fi

SKILL_MD_PATH="$(printf '%s\n' "$MATCHES" | grep -E '(^|/)skills/' | head -n 1 || true)"
if [[ -z "$SKILL_MD_PATH" ]]; then
    SKILL_MD_PATH="$(printf '%s\n' "$MATCHES" | head -n 1)"
fi
SKILL_SRC_DIR="$(dirname "$SKILL_MD_PATH")"

git -C "$TMP_DIR/repo" sparse-checkout set "$SKILL_SRC_DIR"

rm -rf "$DEST_DIR"
mkdir -p "$(dirname "$DEST_DIR")"
cp -r "$TMP_DIR/repo/$SKILL_SRC_DIR" "$DEST_DIR"

"$DOTFILES_DIR/link-agents.sh" --quiet

git -C "$DOTFILES_DIR" add ".agents/skills/$SKILL"
if git -C "$DOTFILES_DIR" diff --cached --quiet; then
    echo "No changes for skill '$SKILL' (already up to date)."
    exit 0
fi

if [[ "$IS_UPDATE" -eq 1 ]]; then
    COMMIT_MSG="chore(skills): update $SKILL skill"
else
    COMMIT_MSG="feat(skills): add $SKILL skill"
fi

git -C "$DOTFILES_DIR" commit -m "$COMMIT_MSG"

if [[ "$NO_PUSH" -eq 0 ]]; then
    git -C "$DOTFILES_DIR" push origin main
fi

echo "Done: $SKILL installed at $DEST_DIR"
