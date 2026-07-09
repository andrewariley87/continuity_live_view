# Story: User can edit a project

**Story ID:** ST-008  
**Epic:** [EP-002 — Project Management](EPIC.md)  
**Phase:** 1  
**Priority:** Medium  
**Status:** ⬜ Not Started

---

## User Story

> As a **project owner**, I want to **edit my project's name and description**, so that **I can keep its details accurate**.

---

## Acceptance Criteria

- [ ] Edit button/link visible on project detail page (owner only)
- [ ] `/projects/:id/edit` loads form pre-filled with current values
- [ ] Only the project owner can edit it — others get 403
- [ ] On success, user is redirected back to the project with a success flash
- [ ] On failure, form re-renders with validation errors

---

## Technical Tasks

### Business Logic
- [ ] Implement `Projects.update_project/2` — takes `project`, `attrs`

### Web Layer
- [ ] Add `edit/2` and `update/2` to `ProjectController`
- [ ] Create `edit.html.heex` — form pre-filled via changeset
- [ ] Add routes: `GET /projects/:id/edit`, `PUT /projects/:id`
- [ ] Guard `edit` and `update` actions: raise 403 if not owner

### Tests
- [ ] Unit: `Projects.update_project/2` returns `{:ok, updated}` / `{:error, changeset}`
- [ ] Controller: owner can update project
- [ ] Controller: non-owner gets 403

### Documentation
- [ ] `@doc` + `@spec` on `update_project/2`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed
