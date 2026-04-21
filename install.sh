#!/usr/bin/env bash
set -euo pipefail

REPO_DIR=$(cd "$(dirname "$0")" && pwd)
SKILL_NAME="memo-local-transcribe"

link_into() {
  local target_dir="$1"
  mkdir -p "$target_dir"
  rm -f "$target_dir/$SKILL_NAME"
  ln -s "$REPO_DIR" "$target_dir/$SKILL_NAME"
}

mkdir -p "$HOME/.local/bin"
rm -f "$HOME/.local/bin/$SKILL_NAME"
ln -s "$REPO_DIR/scripts/memo-local-transcribe" "$HOME/.local/bin/$SKILL_NAME"

link_into "$HOME/.codex/skills"
link_into "$HOME/.claude/skills"
link_into "$HOME/.gemini/skills"
link_into "$HOME/.gemini/antigravity/skills"
link_into "$HOME/.opencode/.opencode/skills"

printf 'Installed %s\n' "$SKILL_NAME"
