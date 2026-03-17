# Detailed Workflows

## When the user has an existing Notion structure

Some users won't want a new hub page — they have their own organization system.

**Detect signals:**
- "I already have projects in Notion"
- "Don't create new pages, just connect to mine"
- "I have a database called [X]"

**Response flow:**
1. Say: "Great — I'll connect to your existing setup. Paste the URL of your Projects database (or Knowledge database), and I'll create a config page pointing to it."
2. Create only the config page with their provided URLs
3. Confirm: "Config page created at [URL]. I'll read it at the start of every session."

---

## Splitting a long session into multiple sub-sessions

When a project sub-task runs long (>30 min of conversation), signal the user:

> "We've covered a lot. Want to archive this checkpoint and continue in a fresh conversation? The state will be saved in Notion so nothing is lost."

This keeps context windows from filling up on a single complex task.

---

## Switching between multiple entries in one session

If the user wants to work on two different projects in the same conversation:

1. Archive the first entry before switching (run Flow 2)
2. Load the second entry (run Flow 1)
3. At the end, archive the second entry

Never try to track two projects simultaneously in one context window.

---

## When the user doesn't know what to work on

If the user opens with something like "what should I do today?" or "what's next?":

1. Fetch the Projects database — list all **Active** entries with their `Next Session Goal` field
2. Fetch the Knowledge database — list all entries sorted by `Depth Level` ascending (shallowest = most room to grow)
3. Present a short menu:

```
Here's what's waiting:

Projects (Active):
• [Project A] → [Next Session Goal]
• [Project B] → [Next Session Goal]

Knowledge (by depth, shallowest first):
• [Topic X] — Level 2 → [Next Direction]
• [Topic Y] — Level 1 → [Next Direction]

Which one?
```

---

## Depth Level guide for knowledge pages

Use this scale consistently when updating a knowledge page:

| Level | Meaning |
|-------|---------|
| 1 | First exposure — aware it exists, no real understanding |
| 2 | Basic concepts — can explain what it is |
| 3 | Mechanism — understand how it works |
| 4 | Framework — can make decisions using it |
| 5 | Mastery — can teach it, see edge cases, know limits |

When archiving a knowledge session, decide if the level increased. A single conversation rarely jumps more than 1 level.

---

## Handling ambiguous project names

If the user says "continue the AI project" and there are two AI-related entries:

Don't guess. List them:
```
I found two matching entries:
1. AI Engineering Skills Map — Level 2, last updated [date]
2. Requirements Clarification Agent — Active, next: [goal]

Which one?
```
