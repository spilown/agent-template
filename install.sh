#!/usr/bin/env bash
# Installs the rule set:
#   1. copies AGENTS.md and .agents/ into each agent's global config folder
#   2. copies hc-templates/*.md into hc's template folder
#
#   bash install.sh        install; existing files that differ are skipped and reported
#   bash install.sh -f     overwrite differing files after backing them up (*.bak-<timestamp>)
#   bash install.sh -n     show what would happen without writing anything
#
# A tool whose config folder does not exist is treated as not installed and skipped.
# hc templates that came from this set (marked in their description) are refreshed without -f;
# other files are never overwritten without it.
set -e

force=0
dry=0
while getopts "fn" opt; do
  case "$opt" in
    f) force=1 ;;
    n) dry=1 ;;
    *) echo "usage: $0 [-f] [-n]" >&2; exit 2 ;;
  esac
done

src="$(cd "$(dirname "$0")" && pwd)"
stamp="$(date +%Y%m%d-%H%M%S)"
marker="(agent-template)"

copied=0
same=0
skipped=""

# place <from> <to> <label>: copy one file, honoring -f / -n. Updates the counters.
place() {
  from="$1"
  to="$2"
  label="$3"
  if [ -e "$to" ]; then
    if cmp -s "$from" "$to"; then
      same=$((same + 1))
      return 0
    fi
    if grep -q "$marker" "$to" 2>/dev/null; then
      : # our own generated file: refresh it
    elif [ "$force" -eq 0 ]; then
      skipped="$skipped $label"
      return 0
    elif [ "$dry" -eq 1 ]; then
      echo "    would back up and overwrite: $to"
    else
      cp "$to" "$to.bak-$stamp"
    fi
  fi
  if [ "$dry" -eq 1 ]; then
    echo "    would write: $to"
  else
    mkdir -p "$(dirname "$to")"
    cp "$from" "$to"
  fi
  copied=$((copied + 1))
}

report() {  # report <name> <dir>
  set -- "$1" "$2" $skipped
  name="$1"
  dir="$2"
  shift 2
  echo "[$name] written $copied, unchanged $same, skipped $#"
  for label in "$@"; do
    echo "    exists with different content: $dir/$label"
  done
  copied=0
  same=0
  skipped=""
}

# install_to <tool name> <config dir> [entry file...]
# Every tool gets AGENTS.md and everything under .agents/; entry files are tool-specific.
install_to() {
  name="$1"
  dir="$2"
  shift 2
  if [ ! -d "$dir" ]; then
    echo "[$name] $dir not found - skipped"
    return 0
  fi
  while IFS= read -r rel; do
    place "$src/$rel" "$dir/$rel" "$rel"
  done < <(
    printf '%s\n' AGENTS.md "$@"
    cd "$src" && find .agents -type f ! -name .DS_Store | sort
  )
  report "$name" "$dir"
}

# hc templates: one file per role and tool, kept in hc-templates/.
install_hc_templates() {
  hcdir="$HOME/.config/herdr-core"
  if [ ! -d "$hcdir" ]; then
    echo "[hc templates] $hcdir not found - skipped"
    return 0
  fi
  for from in "$src"/hc-templates/*.md; do
    file="$(basename "$from")"
    place "$from" "$hcdir/templates/$file" "templates/$file"
  done
  report "hc templates" "$hcdir"
}

install_to "Claude Code" "$HOME/.claude" CLAUDE.md
install_to "Codex" "$HOME/.codex"
install_to "opencode" "$HOME/.config/opencode"
install_to "Gemini" "$HOME/.gemini" GEMINI.md
install_hc_templates
