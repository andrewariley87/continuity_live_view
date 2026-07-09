# Epic: Kanban Board

**Epic ID:** EP-006  
**Phase:** 2  
**Status:** ⬜ Not Started  
**Estimated Weeks:** 3–4

---

## Goal

> Give users a visual Kanban board showing all tasks in a project grouped by status, with the ability to move tasks between columns.

---

## Stories in This Epic

| Story | Title | Status |
|-------|-------|--------|
| [ST-019](ST-019_kanban-view.md) | User can view tasks as a Kanban board | ⬜ |
| [ST-020](ST-020_drag-drop.md) | User can drag tasks between columns | ⬜ |

---

## Out of Scope (deferred)

- WIP limits per column → Phase 3+
- Swimlanes by assignee → Phase 3+
- Real-time board updates for other users → see `REALTIME_COLLABORATION_ROADMAP.md` Phase 2

---

## Dependencies

- Depends on: [EP-003] — tasks must exist with statuses
- Depends on: [EP-005] — board should be filterable by sprint

---

## Notes

> **Jira analogy:** The Kanban board = Jira's Board view.  
> The board is a LiveView — this is where Phoenix really shines over Rails. Status updates happen without page reloads.  
> Drag-and-drop (ST-020) requires a small amount of JavaScript via a LiveView hook. This is the first time we touch JS in this project.
