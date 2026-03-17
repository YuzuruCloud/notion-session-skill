#!/usr/bin/env bash
# Build notion-session.skill — a single self-contained skill file
# Usage: ./build.sh [output]
# Default output: notion-session.skill

set -e

OUT="${1:-notion-session.skill}"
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
