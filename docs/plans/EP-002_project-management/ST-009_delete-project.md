# Story: User can delete a project

**Story ID:** ST-009  
**Epic:** [EP-002 — Project Management](EPIC.md)  
**Phase:** 1  
**Priority:** Medium  
**Status:** ⬜ Not Started

---

## User Story

> As a **project owner**, I want to **delete a project**, so that **I can remove work that is no longer relevant**.

---

## Acceptance Criteria

- [ ] Delete button visible on project detail page (owner only)
- [ ] User is shown a confirmation before deletion ("Are you sure?")
- [ ] On confirm, project and all its tasks/sprints are deleted
- [ ] User is redirected to `/projects` with a success flash
- [ ] Only the project owner can delete — others get 403

---

## Technical Tasks

### Database
- [ ] Ensure `tasks` and `sprints` have `on_delete: :delete_all` on the `project_id` FK

### Business Logic
- [ ] Implement `Projects.delete_project/2` — takes `user`, `project`
- [ ] Returns `{:ok, project}` or `{:error, :unauthorized}`

### Web Layer
- [ ] Add `delete/2` to `ProjectController`
- [ ] Add route: `DELETE /projects/:id`
- [ ] Add confirmation dialog (simple `data-confirm` attribute or LiveView modal)

### Tests
- [ ] Unit: `Projects.delete_project/2` deletes project and cascades
- [ ] Unit: non-owner returns `{:error, :unauthorized}`
- [ ] Controller: owner can delete; redirects to `/projects`
- [ ] Controller: non-owner gets 403

### Documentation
- [ ] `@doc` + `@spec` on `delete_project/2`
- [ ] Note the cascade deletion behaviour in `@doc`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed
