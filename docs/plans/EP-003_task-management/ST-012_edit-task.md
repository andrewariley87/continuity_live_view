# Story: User can edit a task

**Story ID:** ST-012  
**Epic:** [EP-003 — Task Management](EPIC.md)  
**Phase:** 1  
**Priority:** Medium  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **edit a task's title and description**, so that **I can keep the task accurate**.

---

## Acceptance Criteria

- [ ] Edit link visible on the task detail page
- [ ] `/projects/:project_id/tasks/:id/edit` loads form pre-filled
- [ ] On success, redirect back to the task detail with a success flash
- [ ] On failure, re-render form with errors

---

## Technical Tasks

### Business Logic
- [ ] Implement `Tasks.update_task/2` — takes `task`, `attrs`

### Web Layer
- [ ] Add `edit/2` and `update/2` to `TaskController`
- [ ] Create `edit.html.heex` — pre-filled form via changeset

### Tests
- [ ] Unit: `Tasks.update_task/2` returns `{:ok, task}` / `{:error, changeset}`
- [ ] Controller: valid update redirects to show; invalid re-renders form

### Documentation
- [ ] `@doc` + `@spec` on `update_task/2`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed
