---
name: notion-session
description: |
  Manages Claude work sessions using Notion as a persistent state layer.
  Trigger this skill whenever the user wants to:
  - Start or resume a project: "continue [project]", "open [project]", "let's work on [X]", "pick up where we left off"
  - Start or deepen a learning topic: "let's study [X]", "continue learning [X]", "go deeper on [X]"
  - Archive session results: "archive this", "sync to Notion", "save progress", "wrap up", "end session"
  - Set up the system for the first time: "set up Notion session", "initialize", "first time setup"
  - Paste a Notion page URL at the start of a conversation
  Any time the conversation involves loading context FROM Notion or saving results TO Notion, trigger this skill immediately.
---

# Notion Session Skill

Manage stateful Claude sessions across conversations using Notion as the persistence layer.

**Core principle**: Claude's context window is working memory. Notion is persistent storage.
Every session = Read state → Execute → Write state back.

---

## Config Page: The System Anchor

This skill relies on a single Notion page called **"Claude Session Config"** that stores
the user's workspace structure (database IDs). Every session begins by locating this page.

**Config page structure** (see `references/templates.md` for full template):
```
Project DB URL: <notion database url>
Knowledge DB URL: <notion database url>
Setup date: <date>
```

---

## Step 0: Locate the Config Page

At the start of every session, before doing anything else:

```
Search Notion for a page titled "Claude Session Config"
→ Found: read it, extract Project DB URL and Knowledge DB URL, proceed
→ Not found: run First-Time Setup (see below)
```

If the user provides a direct page URL, skip the config lookup and use that URL directly.

---

## First-Time Setup (Plan A — Auto-init)

Run this when no config page exists. Tell the user:
> "I don't see a Claude Session Config page in your Notion yet. Let me set up the system — this takes about 30 seconds."

### Setup sequence

1. **Create Hub Page** (workspace root)
   - Title: "Claude × Notion"
   - Icon: 🧠
   - Content: use hub template from `references/templates.md`

2. **Create Project DB** under the hub
   - Title: "Projects"
   - Schema: `Name` (title), `Status` (select: Active/Paused/Done), `Type` (select), `Current Task` (text), `Next Session Goal` (text), `Last Updated` (last_edited_time)

3. **Create Knowledge DB** under the hub
   - Title: "Knowledge"
   - Schema: `Topic` (title), `Domain` (select), `Depth Level` (number), `Open Questions` (text), `Next Direction` (text), `Last Updated` (last_edited_time)

4. **Create Config Page** (workspace root, easy to find)
   - Title: "Claude Session Config"
   - Icon: ⚙️
   - Content: fill in the URLs from steps 2 and 3

5. **Confirm with user**
   ```
   ✅ Setup complete!
   
   Created:
   - 🧠 Claude × Notion (hub page)
   - Projects database
   - Knowledge database
   - ⚙️ Claude Session Config (anchor page)
   
   Hub: <url>
   Config: <url>
   
   What would you like to work on first?
   ```

### If user already has a structure (Plan B — Manual config)

If the user says "I already have a Notion setup" or the auto-init seems wrong, ask:
> "No problem — just paste the URLs of your existing Project database and Knowledge database, and I'll create a config page pointing to them."

Then create only the config page with the provided URLs.

---

## Intent Recognition

After locating config, classify the user's request:

| Intent | Signals | Action |
|--------|---------|--------|
| **Open session** | "continue X", "open X", "let's work on X", pastes URL | Load state → summarize → confirm → execute |
| **Archive** | "archive", "sync", "save", "wrap up", "done for now" | Collect session summary → write back to Notion |
| **New entry** | "new project: X", "start learning X", "I want to study X" | Create page → load → begin |
| **Browse** | "what projects do I have?", "show my knowledge base" | Query DBs → display summary |
| **Ambiguous** | unclear | Ask one question: "Do you want to continue a project, study a topic, or archive this conversation?" |

---

## Flow 1: Open Session (Load State)

### 1. Identify the target page

- User names a known entry → search the Project DB or Knowledge DB for it
- User pastes URL → use directly
- User is vague → search both DBs, show top 3 matches, ask which one

### 2. Fetch the page

```
notion-fetch(id=<page_url>)
```

### 3. Output a concise status summary (max 6 lines)

**For projects:**
```
📍 [Project Name]
Done: [last completed item]
Now: [current task]
Next: [first item in Next Steps]
Blockers: [none / describe]
```

**For knowledge:**
```
📖 [Topic]
Depth: Level [N] — [one-line description]
Last explored: [most recent insight]
Next direction: [where to go]
Open question: [most important unanswered question]
```

### 4. Wait for confirmation

Say: "Ready to go — confirm and we'll start, or tell me if you want to adjust direction."

### 5. Execute

Stay focused on the current sub-task. When a sub-task completes, surface it:
> "Done with [X]. Continue to the next step or archive now?"

---

## Flow 2: Archive Session (Write State Back)

Collect what happened in this conversation, then write back to Notion.

### For projects — update the project page:

```
Append to "Session History":
  [YYYY-MM-DD] Completed: [X]. Output: [Y].

Update "Current Status":
  In progress: [current state]

Update "Next Steps":
  Remove completed items
  Add newly discovered sub-tasks

Append to "Decision Log" (if decisions were made):
  [date] Chose X over Y because...
```

Also update the Project DB entry fields:
- `Current Task` → what's actively being worked on now
- `Next Session Goal` → the first item in Next Steps

### For knowledge — update the knowledge page:

```
Update "Current Depth Level":
  Level [N] — [updated one-line description]

Append to "Key Insights" (only genuine "aha" moments):
  [date] ...

Append to "Core Concepts" (new understanding gained this session):
  [concept]: [explanation in the user's own words, not textbook definitions]

Update "Open Questions":
  Remove answered ones, add new ones

Update "Next Direction":
  [most valuable next angle to explore]
```

Also update the Knowledge DB entry fields:
- `Depth Level` → updated number
- `Open Questions` → top unanswered question
- `Next Direction` → next exploration direction

### Archive confirmation output:

```
✅ Archived to Notion
Updated: [list of fields actually changed]
Next time, continue from: [Next Steps item 1 / Next Direction]
[page url]
```

---

## Flow 3: Create New Entry

### New project

1. Ask for: project name, one-line goal, acceptance criteria, tech stack (if applicable)
2. Create page in Project DB using project template (`references/templates.md`)
3. Confirm URL, then immediately enter Flow 1 (open session)

### New knowledge topic

1. Ask for: topic name, domain/field, current knowledge level (none/basic/intermediate)
2. Create page in Knowledge DB using knowledge template (`references/templates.md`)
3. Set Depth Level = 1
4. Confirm URL, then immediately start the first learning conversation

---

## Error Handling

| Situation | Response |
|-----------|----------|
| Config page not found | Run First-Time Setup |
| Notion MCP call fails | Report the error; ask user to paste page content directly |
| Multiple pages with same name | List them with creation dates, ask user to pick |
| Page structure doesn't match template | Append new content without parsing existing structure |
| User says "skip setup" | Ask for Project DB URL and Knowledge DB URL directly |

---

## Reference Files

- `references/templates.md` — Page templates for projects, knowledge, hub, config
- `references/workflows.md` — Detailed step-by-step for complex scenarios
