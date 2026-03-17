# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build

```bash
# Build the distributable skill file
./build.sh
# → notion-session-skill.zip

# Build and install into Claude Code
./build.sh --install
# → notion-session-skill.zip + ~/.claude/skills/notion-session-skill.md

# Custom output path
./build.sh dist/notion-session-skill.zip
```

The build concatenates `SKILL.md` + `references/templates.md` + `references/workflows.md` into a single file separated by `---` dividers. The frontmatter from `SKILL.md` must remain at the top (Claude uses it for skill name and trigger detection).

## Architecture

This repo produces a **single distributable file** (`notion-session-skill.zip`) from three source files:

- **`SKILL.md`** — Core skill logic. Contains YAML frontmatter (`name`, `description`) followed by the full behavioral spec: config page lookup, intent classification, Flow 1 (open session), Flow 2 (archive), Flow 3 (create entry), and error handling.
- **`references/templates.md`** — Notion page templates (hub, config, project, knowledge). Referenced by the skill at runtime.
- **`references/workflows.md`** — Detailed step-by-step flows for edge cases (existing Notion setups, multi-entry sessions, ambiguous names, depth level transitions).

The skill is stateless code — all persistent state lives in Notion. The **"Claude Session Config"** page in the user's Notion workspace is the runtime anchor: it stores Project DB URL and Knowledge DB URL, decoupling the skill from any specific workspace structure.

## Distribution

- **Claude.ai web**: upload `notion-session-skill.zip` via Settings → Skills
- **Claude Code CLI**: extract `notion-session-skill.skill` from the zip and copy to `~/.claude/skills/notion-session-skill.md` (or use `./build.sh --install`)
- **Releases**: attach the built `.skill` file as a GitHub Release asset

The pre-built `notion-session-skill.zip` in the repo root is committed for convenience but should be rebuilt before any release.
