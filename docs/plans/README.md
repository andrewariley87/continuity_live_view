# Continuity — Feature Plans

This folder organizes all development work into a three-level hierarchy:

```
Epic  →  Story  →  Tasks
```

| Level | What It Is | Example |
|-------|-----------|---------|
| **Epic** | A large feature area. Too big to ship as one unit. | User Authentication |
| **Story** | One independently shippable unit of user value. | User can register with email/password |
| **Task** | A concrete technical step inside a story. | Create users migration |

> **Rails analogy:** Think of an Epic as a Rails engine or major namespace, a Story as a GitHub issue, and a Task as a commit or PR.

---

## Structure

```
plans/
  _templates/
    EPIC_TEMPLATE.md      ← Copy this when creating a new epic
    STORY_TEMPLATE.md     ← Copy this when creating a new story
  EP-001_user-authentication/
    EPIC.md
    ST-001_user-registration.md
    ST-002_user-login.md
    ...
  EP-002_project-management/
    EPIC.md
    ST-006_create-project.md
    ...
```

---

## Before You Start — One-Time Setup

These are not stories. Do them once before writing any code.

**1. Verify Phoenix-generated test helpers exist:**
```bash
ls test/support/data_case.ex   # context/schema tests
ls test/support/conn_case.ex   # controller/LiveView tests
```
Phoenix generates both automatically. If they're missing, something went wrong with the project setup.

**2. Migration dependency order** — create migrations in this sequence (parent tables must exist before child tables):
```
1. users
2. projects        (FK → users)
3. sprints         (FK → projects)
4. tasks           (FK → projects, FK → sprints)
5. comments        (FK → tasks, FK → users)
6. agents
```
Each migration is created inside its own epic, not all at once. This table is just a reminder of the order.

---

## All Epics

### Phase 1 — Foundation (Weeks 1–2)

| Epic | Title | Stories | Status |
|------|-------|---------|--------|
| [EP-001](EP-001_user-authentication/EPIC.md) | User Authentication | 5 | ⬜ Not Started |
| [EP-002](EP-002_project-management/EPIC.md) | Project Management | 4 | ⬜ Not Started |
| [EP-003](EP-003_task-management/EPIC.md) | Task Management | 5 | ⬜ Not Started |

> EP-004 was dissolved. Migrations belong to each epic; test fixtures are added in ST-001, ST-006, ST-010.

### Phase 2 — Core Features (Weeks 3–5)

| Epic | Title | Stories | Status |
|------|-------|---------|--------|
| [EP-005](EP-005_sprint-management/EPIC.md) | Sprint Management | 2 | ⬜ Not Started |
| [EP-006](EP-006_kanban-board/EPIC.md) | Kanban Board | 2 | ⬜ Not Started |
| [EP-007](EP-007_comments/EPIC.md) | Comments | 2 | ⬜ Not Started |
| [EP-008](EP-008_task-enhancements/EPIC.md) | Task Enhancements | 3 | ⬜ Not Started |

### Phase 3 — Agent Foundation (Weeks 6–7)

| Epic | Title | Stories | Status |
|------|-------|---------|--------|
| [EP-009](EP-009_agent-system/EPIC.md) | Agent System | 3 | ⬜ Not Started |

---

## All Stories

### Phase 1

| Story | Title | Epic | Status |
|-------|-------|------|--------|
| [ST-001](EP-001_user-authentication/ST-001_user-registration.md) | User can register | EP-001 | ⬜ |
| [ST-002](EP-001_user-authentication/ST-002_user-login.md) | User can log in | EP-001 | ⬜ |
| [ST-003](EP-001_user-authentication/ST-003_user-logout.md) | User can log out | EP-001 | ⬜ |
| [ST-004](EP-001_user-authentication/ST-004_protected-routes.md) | Protected routes require auth | EP-001 | ⬜ |
| [ST-005](EP-001_user-authentication/ST-005_user-roles.md) | Admin can manage user roles | EP-001 | ⬜ |
| [ST-006](EP-002_project-management/ST-006_create-project.md) | User can create a project | EP-002 | ⬜ |
| [ST-007](EP-002_project-management/ST-007_view-projects.md) | User can view their projects | EP-002 | ⬜ |
| [ST-008](EP-002_project-management/ST-008_edit-project.md) | User can edit a project | EP-002 | ⬜ |
| [ST-009](EP-002_project-management/ST-009_delete-project.md) | User can delete a project | EP-002 | ⬜ |
| [ST-010](EP-003_task-management/ST-010_create-task.md) | User can create a task | EP-003 | ⬜ |
| [ST-011](EP-003_task-management/ST-011_view-tasks.md) | User can view tasks | EP-003 | ⬜ |
| [ST-012](EP-003_task-management/ST-012_edit-task.md) | User can edit a task | EP-003 | ⬜ |
| [ST-013](EP-003_task-management/ST-013_delete-task.md) | User can delete a task | EP-003 | ⬜ |
| [ST-014](EP-003_task-management/ST-014_task-status.md) | User can update task status | EP-003 | ⬜ |

> ST-015 and ST-016 are retired (EP-004 dissolved). Next available story ID is **ST-029**.

### Phase 2

| Story | Title | Epic | Status |
|-------|-------|------|--------|
| [ST-017](EP-005_sprint-management/ST-017_manage-sprints.md) | User can create & manage sprints | EP-005 | ⬜ |
| [ST-018](EP-005_sprint-management/ST-018_sprint-lifecycle.md) | User can start & complete sprints | EP-005 | ⬜ |
| [ST-019](EP-006_kanban-board/ST-019_kanban-view.md) | User can view tasks as a Kanban board | EP-006 | ⬜ |
| [ST-020](EP-006_kanban-board/ST-020_drag-drop.md) | User can drag tasks between columns | EP-006 | ⬜ |
| [ST-021](EP-007_comments/ST-021_add-comments.md) | User can add a comment to a task | EP-007 | ⬜ |
| [ST-022](EP-007_comments/ST-022_manage-comments.md) | User can edit and delete comments | EP-007 | ⬜ |
| [ST-023](EP-008_task-enhancements/ST-023_task-assignments.md) | User can assign tasks to members | EP-008 | ⬜ |
| [ST-024](EP-008_task-enhancements/ST-024_priority-and-type.md) | User can set task priority and type | EP-008 | ⬜ |
| [ST-025](EP-008_task-enhancements/ST-025_story-points.md) | User can add story points | EP-008 | ⬜ |

### Phase 3

| Story | Title | Epic | Status |
|-------|-------|------|--------|
| [ST-026](EP-009_agent-system/ST-026_agent-registry.md) | Agents can register and be discovered | EP-009 | ⬜ |
| [ST-027](EP-009_agent-system/ST-027_agent-api.md) | Agents can query and update tasks | EP-009 | ⬜ |
| [ST-028](EP-009_agent-system/ST-028_agent-status-tracking.md) | Agent actions are tracked and audited | EP-009 | ⬜ |

---

## Definition of Done (applies to every story)

A story is **done** when:
- [ ] All acceptance criteria are met
- [ ] All technical tasks are complete
- [ ] Tests written and passing
- [ ] `@moduledoc` on all new modules
- [ ] `@doc` and `@spec` on all public functions
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Adding a New Epic

See **[_templates/HOW_TO_CREATE_AN_EPIC.md](_templates/HOW_TO_CREATE_AN_EPIC.md)** for the full step-by-step guide, including:
- How to pick the next EP/ST number
- How to decide if something is an epic vs a story
- Story slicing patterns with examples from this project
- A table of all planned-but-not-yet-written epics (EP-007 → EP-018)

---

## Naming Conventions

- Epics: `EP-NNN_kebab-case-title/`
- Stories: `ST-NNN_kebab-case-title.md`
- Status markers: `⬜ Not Started` `🔄 In Progress` `✅ Done`
