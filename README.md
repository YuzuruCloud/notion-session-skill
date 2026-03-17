# notion-session

A Claude skill that uses Notion as a persistent state layer for multi-session projects and learning.

**The problem it solves**: Claude has no memory between conversations. If you're working on a long project or learning a complex topic across many sessions, you lose all context when the conversation ends.

**The solution**: Every session, Claude reads your current state from Notion, executes, then writes the updated state back. Your Notion workspace becomes the persistent memory that Claude lacks.

---

## How it works

```
New conversation
      ↓
Claude reads your Notion page (project state or knowledge page)
      ↓
Outputs a 5-line status summary → you confirm
      ↓
Work happens (code, analysis, learning, design)
      ↓
You say "archive" → Claude writes results back to Notion
      ↓
Close conversation safely — state is preserved
```

---

## Quick Start

### 1. Install the skill

Download `notion-session-skill.zip` from [Releases](../../releases), extract it, and upload the `.skill` file in:
Claude.ai → Settings → Skills → Upload skill

### 2. Connect Notion

Make sure your Claude account has the **Notion MCP** connected.
Claude.ai → Settings → Integrations → Notion

### 3. First session

Start a new conversation and say:

```
Set up Notion session
```

Claude will automatically create:
- A hub page ("Claude × Notion")
- A Projects database
- A Knowledge database
- A config page ("Claude Session Config") that anchors everything

### 4. Start working

```
Continue [project name]
```
```
Start learning [topic]
```
```
What should I work on today?
```

### 5. End every session

```
Archive
```

Claude will summarize what was done, update all relevant Notion fields, and confirm what's saved.

---

## Using with an existing Notion setup

If you already have project or knowledge databases in Notion:

```
Connect to my existing Notion setup
```

Claude will ask for your database URLs and create only the config page — no new databases created.

---

## Packaging as a skill file

A Claude skill must be a **single self-contained file**. Because `SKILL.md` references
`references/templates.md` and `references/workflows.md`, you need to bundle them first.

### Build

```bash
chmod +x build.sh
./build.sh
# → notion-session-skill.zip
```

Optional — specify a custom output path:

```bash
./build.sh dist/notion-session-skill.zip
```

### What the build does

```
SKILL.md  +  references/templates.md  +  references/workflows.md
                            ↓
                   notion-session-skill.zip   (single merged file)
```

The output keeps the frontmatter from `SKILL.md` at the top (required by Claude for skill
name and trigger detection), then appends the reference sections separated by `---` dividers.

### Upload

1. Run `./build.sh` → get `notion-session-skill.zip`
2. In Claude.ai: **Settings → Skills → Upload skill**
3. Select `notion-session-skill.zip`

For releases, attach the built `.skill` file as a release asset so users can download it
directly without needing to clone the repo or run the build.

---

## Using in Claude Code CLI

Claude Code loads skills from `~/.claude/skills/` (global) or `.claude/skills/` (project-level).
The built `.skill` file is a plain Markdown file — just copy it there.

### Build and install in one step

```bash
./build.sh --install
# Built: notion-session-skill.zip (N lines)
# Installed: ~/.claude/skills/notion-session-skill.md
```

### Or install manually

```bash
unzip -p notion-session-skill.zip notion-session-skill.skill > ~/.claude/skills/notion-session-skill.md
```

Once installed, the skill is available in every Claude Code session automatically — the same
trigger phrases apply (`continue [project]`, `archive`, etc.).

> **Note:** Notion MCP must also be connected in Claude Code. Configure it in your MCP settings
> (`~/.claude/mcp.json` or project-level `.claude/mcp.json`).

---

## Skill structure

```
notion-session/
├── SKILL.md                  ← Core skill logic (skill frontmatter lives here)
├── build.sh                  ← Bundles everything into notion-session-skill.zip
└── references/
    ├── templates.md          ← Page templates (project, knowledge, hub, config)
    └── workflows.md          ← Detailed flows for edge cases
```

### The config page

Once set up, a page called **"Claude Session Config"** lives in your Notion workspace. It stores the URLs of your databases so Claude can find them at the start of every session.

You can move this page anywhere in your workspace, but **don't rename it** — the skill searches for it by name.

---

## Trigger phrases

The skill activates on phrases like:

| What you say | What happens |
|---|---|
| `continue [project]` | Loads project state, summarizes, waits for confirmation |
| `open [project]` | Same |
| `start learning [topic]` | Creates knowledge page, begins first session |
| `go deeper on [topic]` | Loads knowledge page, resumes from last direction |
| `archive` | Writes session results back to Notion |
| `sync to Notion` | Same |
| `what should I work on?` | Lists all active projects + shallowest knowledge topics |
| `set up Notion session` | Runs first-time setup |

---

## Knowledge depth levels

When you're using knowledge pages, Claude tracks your understanding on a 1–5 scale:

| Level | Meaning |
|-------|---------|
| 1 | First exposure — aware it exists |
| 2 | Basic concepts — can explain what it is |
| 3 | Mechanism — understand how it works |
| 4 | Framework — can make decisions using it |
| 5 | Mastery — can teach it, handle edge cases |

A single conversation rarely jumps more than one level. That's intentional — genuine understanding takes time.

---

## Requirements

- Claude.ai with Skills support, **or** Claude Code CLI (with skill installed to `~/.claude/skills/`)
- Notion MCP connected to Claude
- A Notion account (free tier works)

---

## Design notes

**Why Notion and not a document?**
Notion's MCP integration lets Claude read and write structured data (databases, properties) not just freeform text. The Project DB and Knowledge DB have typed fields (status, depth level, dates) that make the system queryable — "show all active projects" or "sort by depth ascending" works because the data is structured.

**Why a config page instead of hardcoding?**
Each user's Notion has different database IDs. The config page is the user-specific adapter between the generic skill logic and their specific workspace. It also means you can point the skill at different databases without reinstalling it.

**Why not just use Claude's memory feature?**
Claude's built-in memory stores facts across conversations, but it's not designed for structured state like "the current Next Steps list for a software project" or "the full mental model I've built about a topic." Notion gives you a proper document with history, structure, and manual editability.

---

## License

MIT
