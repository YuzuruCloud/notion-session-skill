#!/usr/bin/env bash
# Build notion-session-skill.zip — distributable skill archive
# Usage: ./build.sh [output] [--install]
#   --install   also install to ~/.claude/skills/notion-session-skill.md
#               for use in Claude Code CLI
# Default output: notion-session-skill.zip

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

OUT="${POSITIONAL[0]:-notion-session-skill.zip}"
FOLDER="notion-session-skill"
INNER_NAME="$FOLDER/SKILL.md"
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

# Merge source files, then zip using Python (cross-platform)
TMPDIR_BUILD="$(mktemp -d)"
mkdir -p "$TMPDIR_BUILD/$FOLDER"
MERGED="$TMPDIR_BUILD/$INNER_NAME"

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
} > "$MERGED"

python - "$TMPDIR_BUILD" "$OUT" "$FOLDER" <<'PYEOF'
import sys, zipfile, os
tmpdir, out, folder = sys.argv[1], sys.argv[2], sys.argv[3]
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as zf:
    for root, dirs, files in os.walk(os.path.join(tmpdir, folder)):
        for fname in files:
            fpath = os.path.join(root, fname)
            arcname = os.path.relpath(fpath, tmpdir)
            zf.write(fpath, arcname)
PYEOF

rm -rf "$TMPDIR_BUILD"

echo "Built: $OUT"

if [[ "$INSTALL" == true ]]; then
  SKILLS_DIR="$HOME/.claude/skills"
  mkdir -p "$SKILLS_DIR"
  python - "$OUT" "$INNER_NAME" "$SKILLS_DIR/notion-session-skill.md" <<'PYEOF'
import sys, zipfile
src, inner, dest = sys.argv[1], sys.argv[2], sys.argv[3]
with zipfile.ZipFile(src) as zf:
    with open(dest, 'wb') as f:
        f.write(zf.read(inner))
PYEOF

  echo "Installed: $SKILLS_DIR/notion-session-skill.md"
fi
