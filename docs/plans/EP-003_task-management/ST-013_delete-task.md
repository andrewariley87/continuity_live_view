# Story: User can delete a task

**Story ID:** ST-013  
**Epic:** [EP-003 — Task Management](EPIC.md)  
**Phase:** 1  
**Priority:** Medium  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **delete a task**, so that **I can remove work that is no longer needed**.

---

## Acceptance Criteria

- [ ] Delete button visible on the task detail page
- [ ] User confirms before deletion
- [ ] Task and its comments are deleted
- [ ] User is redirected to the project's task list with a success flash

---

## Technical Tasks

### Business Logic
- [ ] Implement `Tasks.delete_task/1` — takes `task`
- [ ] Ensure `comments` have `on_delete: :delete_all` on `task_id` FK

### Web Layer
- [ ] Add `delete/2` to `TaskController`
- [ ] Add route: `DELETE /projects/:project_id/tasks/:id`

### Tests
- [ ] Unit: `Tasks.delete_task/1` deletes task and its comments
- [ ] Controller: delete redirects to task list with flash

### Documentation
- [ ] `@doc` + `@spec` on `delete_task/1`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed
