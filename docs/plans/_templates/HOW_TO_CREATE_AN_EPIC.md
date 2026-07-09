# How to Create a New Epic

Use this guide whenever you are ready to plan a new feature area. It covers the full process: deciding what belongs in an epic, numbering, folder setup, writing stories, and staying consistent with what's already been built.

---

## Step 1 — Check the Next ID

Open `docs/plans/README.md` and find the highest existing EP number. Increment by one.

| Currently exists | Next ID to use |
|-----------------|----------------|
| EP-001 → EP-006 (EP-004 dissolved) | **EP-007** |

Do the same for stories — find the highest ST number across all epics and increment.

| Currently exists | Next ID to use |
|-----------------|----------------|
| ST-001 → ST-028 (ST-015, ST-016 retired) | **ST-029** |

> ⚠️ **Skip ST-015 and ST-016** — those IDs are retired. EP-004 was dissolved; its work was absorbed into the individual epics.

---

## Step 2 — Decide if it Really is an Epic

Ask these questions before creating a new epic:

| Question | If YES | If NO |
|----------|--------|-------|
| Does it span more than ~3 days of work? | Epic ✅ | Single story instead |
| Does it contain more than one independently shippable unit? | Epic ✅ | Single story instead |
| Does it group work around a single user-facing feature area? | Epic ✅ | Merge into existing epic |
| Could two different stories inside it be shipped weeks apart? | Epic ✅ | Maybe one story is enough |

**Rule of thumb:** If you can ship it in one PR, it's a story, not an epic.

---

## Step 3 — Create the Folder and EPIC.md

```bash
# Replace NNN with your next EP number and use-kebab-case for the name
mkdir docs/plans/EP-NNN_feature-name
cp docs/plans/_templates/EPIC_TEMPLATE.md docs/plans/EP-NNN_feature-name/EPIC.md
```

Fill in every field. Nothing should be left as `[placeholder]`.

### What makes a good Epic Goal?

The Goal should be **one sentence** answering: *what user problem does this solve?*

```
✅ Good: "Allow users to receive in-app notifications when a task is assigned to them."
❌ Bad:  "Notifications system"
❌ Bad:  "Build the notification feature including the notification bell, email fallback, 
          and admin controls for notification preferences across all resource types."
```

---

## Step 4 — Break It Into Stories

A story must be:
- **Independently shippable** — you could merge it to main and deploy it without the other stories
- **Vertically sliced** — it touches DB + logic + UI + tests, not just one layer
- **User-valuable** — a real person gets something from it

### Slicing patterns (with examples from this project)

**By action (CRUD):**
```
EP-002 Project Management
  ST-006  Create a project
  ST-007  View projects
  ST-008  Edit a project
  ST-009  Delete a project
```

**By lifecycle stage:**
```
EP-005 Sprint Management
  ST-017  Create and manage sprints   ← setup
  ST-018  Start and complete sprints  ← transitions
```

**By user role or perspective:**
```
EP-001 User Authentication
  ST-001  Visitor can register
  ST-002  User can log in
  ST-003  User can log out
  ST-004  Routes enforce authentication   ← developer-facing
  ST-005  Admin can manage roles          ← admin-facing
```

**By complexity (simple UI first, interactive second):**
```
EP-006 Kanban Board
  ST-019  View tasks grouped by status    ← read-only first
  ST-020  Drag tasks between columns      ← interactive second
```

### Anti-patterns to avoid

| Anti-pattern | Example | Fix |
|-------------|---------|-----|
| Layer story | "Create the database schema for notifications" | Slice vertically — include schema + logic + UI |
| God story | "Build the entire notifications system" | Split into 3–5 smaller stories |
| Technical task masquerading as a story | "Refactor the task context" | Put it in the Notes section of the epic as a task, or create a tech-debt epic |

---

## Step 5 — Create Story Files

```bash
cp docs/plans/_templates/STORY_TEMPLATE.md docs/plans/EP-NNN_feature-name/ST-NNN_story-name.md
```

Repeat for each story. Fill in every section — do not leave placeholders.

### Acceptance Criteria checklist

Good AC is **observable and testable**. Write it as something you could verify by clicking through the app or reading a test output.

```
✅ "Clicking 'Save' with an empty title shows the error 'Title is required'"
✅ "Visiting /projects/:id as a non-owner returns HTTP 404"
❌ "Title validation works"
❌ "Permissions are handled"
```

### Technical Tasks must cover all four layers

Every story file should have tasks in these sections (leave a section out only if genuinely not needed):

1. **Database** — migration, index, FK constraint
2. **Business Logic** — context functions with `@spec` types noted
3. **Web Layer** — controller action or LiveView event handler
4. **Tests** — at least one unit test and one controller/LiveView test
5. **Documentation** — `@moduledoc`, `@doc`, `@spec`, examples

---

## Step 6 — Update the README

Open `docs/plans/README.md` and:
1. Add the epic to the correct phase table
2. Add each story to the "All Stories" table
3. Keep status as `⬜ Not Started`

---

## Step 7 — Update IMPLEMENTATION_CHECKLIST.md (optional)

If the epic is planned for MVP, add a lightweight entry to `docs/IMPLEMENTATION_CHECKLIST.md` referencing the plan folder.

---

## Planned but Not Yet Written Epics

These come from the roadmap documents. When you are ready to build them, start at Step 1 above.

### Phase 2 (partially written — pick up from EP-007)

| ID to use | Feature | Source doc |
|-----------|---------|-----------|
| EP-007 | Comments on tasks | `IMPLEMENTATION_CHECKLIST.md` Phase 2 |
| EP-008 | Task enhancements (assignments, priority, type, story points) | `IMPLEMENTATION_CHECKLIST.md` Phase 2 |

### Phase 3

| ID to use | Feature | Source doc |
|-----------|---------|-----------|
| EP-009 | Agent registry | `IMPLEMENTATION_CHECKLIST.md` Phase 3 |
| EP-010 | Agent API endpoints | `IMPLEMENTATION_CHECKLIST.md` Phase 3 |
| EP-011 | Agent status tracking & audit | `IMPLEMENTATION_CHECKLIST.md` Phase 3 |

### Phase 4 (from roadmap docs)

| ID to use | Feature | Source doc |
|-----------|---------|-----------|
| EP-012 | OAuth2 authentication | `AUTH_ROADMAP.md` Phase 2 |
| EP-013 | Agent token service | `AUTH_ROADMAP.md` Phase 3 |
| EP-014 | Real-time notifications | `REALTIME_COLLABORATION_ROADMAP.md` Phase 2 |
| EP-015 | Webhooks & external integrations | `EXTENSIBILITY_ROADMAP.md` Phase 3 |
| EP-016 | Plugin architecture | `EXTENSIBILITY_ROADMAP.md` Phase 4 |
| EP-017 | Multi-user editing (lock-based) | `REALTIME_COLLABORATION_ROADMAP.md` Phase 3 |
| EP-018 | Activity streams | `REALTIME_COLLABORATION_ROADMAP.md` Phase 4 |

---

## Naming Conventions Reference

| Thing | Format | Example |
|-------|--------|---------|
| Epic folder | `EP-NNN_kebab-case-title/` | `EP-007_comments/` |
| Epic file | `EPIC.md` (always) | `EP-007_comments/EPIC.md` |
| Story file | `ST-NNN_kebab-case-title.md` | `ST-021_add-comments.md` |
| Status: not started | `⬜ Not Started` | — |
| Status: in progress | `🔄 In Progress` | — |
| Status: done | `✅ Done` | — |

---

## Quality Checklist (before committing a new epic)

- [ ] Epic folder created with correct `EP-NNN` prefix
- [ ] `EPIC.md` has a one-sentence Goal (no placeholders)
- [ ] Out of Scope section lists what is explicitly deferred
- [ ] Every story is independently shippable
- [ ] Every story file has all four task layers (DB / Logic / Web / Tests)
- [ ] Every story has a Documentation task section
- [ ] `docs/plans/README.md` is updated with the new epic and stories
- [ ] Story IDs are sequential and unique across the whole project
