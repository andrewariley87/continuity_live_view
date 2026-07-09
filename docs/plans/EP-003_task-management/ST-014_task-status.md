# Story: User can update task status

**Story ID:** ST-014  
**Epic:** [EP-003 — Task Management](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **change a task's status (todo → in progress → done)**, so that **I can track its progress**.

---

## Acceptance Criteria

- [ ] Status can be set to: `todo`, `in_progress`, `done`
- [ ] Status is displayed as a labelled badge (coloured by status)
- [ ] User can update status from the task detail page via a dropdown or button
- [ ] Status change is saved immediately (no full form re-submit required)
- [ ] Invalid status values are rejected

---

## Technical Tasks

### Business Logic
- [ ] Implement `Tasks.update_status/2` — takes `task`, `status` atom
- [ ] Validate status is one of the allowed enum values

### Web Layer
- [ ] Add a LiveView status selector component on the task detail page
  - [ ] Sends `phx-change` event on dropdown change
  - [ ] Calls `Tasks.update_status/2` in `handle_event/3`
  - [ ] Updates badge in-place without full page reload

### Tests
- [ ] Unit: `Tasks.update_status/2` returns `{:ok, task}` for valid status
- [ ] Unit: returns `{:error, changeset}` for invalid status
- [ ] LiveView: selecting a status updates the badge

### Documentation
- [ ] `@doc` + `@spec` on `update_status/2`
- [ ] Document allowed status values in `Task` schema `@moduledoc`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> This is your first real LiveView feature! The status dropdown is a great learning exercise.  
> `phx-change` fires a server event on every change — no JavaScript needed.  
> See `docs/RAILS_TO_PHOENIX_GUIDE.md` → LiveView section.
