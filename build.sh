#!/usr/bin/env bash
# Build notion-session.skill — a single self-contained skill file
# Usage: ./build.sh [output] [--install]
#   --install   also copy the built file to ~/.claude/skills/notion-session.md
#               for use in Claude Code CLI
# Default output: notion-session.skill

set -e

INSTALL=false
POSITIONAL=()
for arg in "$@"; do
  if [[ "$arg" == "--install" ]]; then
    INSTALL=true
  else
    POSITIONAL+=("$arg")
  fi
done

OUT="${POSITIONAL[0]:-notion-session.skill}"
SKILL_MD="SKILL.md"
TEMPLATES="references/templates.md"
WORKFLOWS="references/workflows.md"

# Verify source files exist
for f in "$SKILL_MD" "$TEMPLATES" "$WORKFLOWS"; do
  if [[ ! -f "$f" ]]; then
    echo "ERROR: missing $f" >&2
    exit 1
  fi
done

{
  cat "$SKILL_MD"
  echo ""
  echo "---"
  echo ""
  cat "$TEMPLATES"
  echo ""
  echo "---"
  echo ""
  cat "$WORKFLOWS"
} > "$OUT"

echo "Built: $OUT ($(wc -l < "$OUT") lines)"

if [[ "$INSTALL" == true ]]; then
  SKILLS_DIR="$HOME/.claude/skills"
  mkdir -p "$SKILLS_DIR"
  cp "$OUT" "$SKILLS_DIR/notion-session.md"
  echo "Installed: $SKILLS_DIR/notion-session.md"
fi
