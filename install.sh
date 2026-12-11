#!/usr/bin/env bash
# Installs the rule set:
#   1. copies AGENTS.md (and the tool's entry file) into each agent's global config folder
#   2. with a profile: installs the hc templates that profile may use and removes the others
#
#   bash install.sh [-f] [-n] [work|personal|generic]
#
#   (no profile)   rules only; hc templates are left as they are
#   -f             overwrite differing files after backing them up (*.bak-<timestamp>)
#   -n             show what would happen without writing anything
#
# A tool whose config folder does not exist is treated as not installed and skipped.
# Only hc templates that came from this set (marked in their description) are ever
# refreshed without -f or removed; other files are never touched without -f.
set -e

# Which tools each profile may use. A template's tool is the first word of its command.
tools_for() {
  case "$1" in
    work|generic) echo "claude codex" ;;
    personal)     echo "agy" ;;
    *)            return 1 ;;
  esac
}

force=0
dry=0
while getopts "fn" opt; do
  case "$opt" in
    f) force=1 ;;
    n) dry=1 ;;
    *) echo "usage: $0 [-f] [-n] [work|personal|generic]" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
profile="${1:-}"
if [ -n "$profile" ] && ! tools_for "$profile" > /dev/null; then
  echo "unknown profile: $profile (use work, personal or generic)" >&2
  exit 2
fi

src="$(cd "$(dirname "$0")" && pwd)"
stamp="$(date +%Y%m%d-%H%M%S)"
marker="(agent-template)"

copied=0
same=0
removed=0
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
    if grep -q "^description:.*$marker" "$to" 2>/dev/null; then
      : # a template from this set: refresh it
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
  echo "[$name] written $copied, unchanged $same, removed $removed, skipped $#"
  for label in "$@"; do
    echo "    exists with different content: $dir/$label"
  done
  copied=0
  same=0
  removed=0
  skipped=""
}

# install_rules <tool name> <config dir> [entry file...]
install_rules() {
  name="$1"
  dir="$2"
  shift 2
  if [ ! -d "$dir" ]; then
    echo "[$name] $dir not found - skipped"
    return 0
  fi
  for rel in AGENTS.md "$@"; do
    place "$src/$rel" "$dir/$rel" "$rel"
  done
  report "$name" "$dir"
}

tool_of() {  # first word of the template's command line
  sed -n 's/^command:[[:space:]]*\([^[:space:]]*\).*/\1/p' "$1" | head -n 1
}

allowed() {  # allowed <tool>
  for t in $(tools_for "$profile"); do
    [ "$t" = "$1" ] && return 0
  done
  return 1
}

install_hc_templates() {
  hcdir="$HOME/.config/herdr-core"
  if [ ! -d "$hcdir" ]; then
    echo "[hc templates] $hcdir not found - skipped"
    return 0
  fi
  if [ -z "$profile" ]; then
    echo "[hc templates] no profile given - left as they are"
    return 0
  fi
  # Remove this set's templates whose tool the profile may not use.
  for old in "$hcdir"/templates/*.md; do
    [ -e "$old" ] || continue
    grep -q "^description:.*$marker" "$old" 2>/dev/null || continue
    if ! allowed "$(tool_of "$old")" || [ ! -e "$src/hc-templates/$(basename "$old")" ]; then
      if [ "$dry" -eq 1 ]; then
        echo "    would remove: $old"
      else
        rm "$old"
      fi
      removed=$((removed + 1))
    fi
  done
  for from in "$src"/hc-templates/*.md; do
    allowed "$(tool_of "$from")" || continue
    file="$(basename "$from")"
    place "$from" "$hcdir/templates/$file" "templates/$file"
  done
  if [ "$dry" -eq 0 ]; then
    printf '%s\n' "$profile" > "$hcdir/agent-profile"
  fi
  report "hc templates: $profile" "$hcdir"
}

install_rules "Claude Code" "$HOME/.claude" CLAUDE.md
install_rules "Codex" "$HOME/.codex"
install_rules "opencode" "$HOME/.config/opencode"
install_rules "Gemini" "$HOME/.gemini" GEMINI.md
install_hc_templates
