#!/bin/bash
# Symlink skills into each agent's global skills folder, so that `git pull` in
# the source repo updates every agent at once. Safe to re-run. Real folders
# that are in the way are moved to a backup first; links whose skill was
# removed upstream are cleaned up.
#
#   tstack (this repo)                     -> Claude, Codex, Antigravity, Gemini CLI
#   ~/Developer/flutter-agent-plugins      -> Claude, Antigravity, Gemini CLI
#     (Codex gets the Flutter skills from its dart-flutter plugin instead)
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
flutter="$HOME/Developer/flutter-agent-plugins"
backup="$HOME/.tstack-backup/$(date +%Y%m%d-%H%M%S)"

claude="$HOME/.claude/skills"
codex="$HOME/.codex/skills"
antigravity="$HOME/.gemini/config/skills"
gemini_cli="$HOME/.gemini/skills"

# link <source skills dir> <target dir>...
link() {
  local src_root="$1"; shift
  local dir src name dest n
  for dir in "$@"; do
    mkdir -p "$dir"
    # Drop links into this source whose skill no longer exists.
    for dest in "$dir"/*; do
      [ -L "$dest" ] || continue
      case "$(readlink "$dest")" in
        "$src_root"/*) [ -e "$dest" ] || rm "$dest" ;;
      esac
    done
    n=0
    for src in "$src_root"/*/; do
      [ -f "$src/SKILL.md" ] || continue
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
      n=$((n + 1))
    done
    echo "linked $n skills from $(basename "$(dirname "$src_root")") into $dir"
  done
}

link "$repo/skills" "$claude" "$codex" "$antigravity" "$gemini_cli"

if [ -d "$flutter/skills" ]; then
  link "$flutter/skills" "$claude" "$antigravity" "$gemini_cli"
fi
