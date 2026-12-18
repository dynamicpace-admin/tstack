#!/bin/bash
# Symlink every tstack skill into each agent's global skills folder, so that
# `git pull` here updates Claude Code, Codex and Gemini (Antigravity + CLI) at once.
# Safe to re-run. Real folders that are in the way are moved to a backup first.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
backup="$HOME/.tstack-backup/$(date +%Y%m%d-%H%M%S)"
targets=(
  "$HOME/.claude/skills"          # Claude Code (and T3 Code's Claude provider)
  "$HOME/.codex/skills"           # Codex
  "$HOME/.gemini/config/skills"   # Antigravity (Gemini)
  "$HOME/.gemini/skills"          # Gemini CLI
)

for dir in "${targets[@]}"; do
  mkdir -p "$dir"
  for src in "$repo"/skills/*/; do
    name="$(basename "$src")"
    dest="$dir/$name"
    if [ -L "$dest" ]; then
      rm "$dest"
    elif [ -e "$dest" ]; then
      mkdir -p "$backup/$(basename "$(dirname "$dir")")"
      mv "$dest" "$backup/$(basename "$(dirname "$dir")")/$name"
      echo "backed up $dest -> $backup"
    fi
    ln -s "${src%/}" "$dest"
  done
  echo "linked $(ls "$repo/skills" | wc -l | tr -d ' ') skills into $dir"
done
