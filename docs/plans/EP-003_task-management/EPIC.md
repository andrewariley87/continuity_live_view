# Epic: Task Management

**Epic ID:** EP-003  
**Phase:** 1  
**Status:** ⬜ Not Started  
**Estimated Weeks:** 1–2

---

## Goal

> Allow users to create, view, edit, delete, and change the status of tasks within a project.

---

## Stories in This Epic

| Story | Title | Status |
|-------|-------|--------|
| [ST-010](ST-010_create-task.md) | User can create a task | ⬜ |
| [ST-011](ST-011_view-tasks.md) | User can view tasks in a project | ⬜ |
| [ST-012](ST-012_edit-task.md) | User can edit a task | ⬜ |
| [ST-013](ST-013_delete-task.md) | User can delete a task | ⬜ |
| [ST-014](ST-014_task-status.md) | User can update task status | ⬜ |

---

## Out of Scope (deferred)

- Task assignments → EP-008 (ST-023)
- Priority / type fields → EP-008 (ST-024)
- Story points → EP-008 (ST-025)
- Comments on tasks → EP-007
- Drag-and-drop between statuses → EP-006 (Kanban)

---

## Dependencies

- Depends on: [EP-002] — tasks belong to projects
- Depends on: [EP-001] — must be authenticated

---

## Notes

> **Jira analogy:** A Task in Continuity = an Issue in Jira.  
> The `type` field (task/bug/feature) is added in EP-008 to keep this epic focused on CRUD fundamentals.
