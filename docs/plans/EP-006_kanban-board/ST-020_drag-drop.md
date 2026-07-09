# Story: User can drag tasks between columns

**Story ID:** ST-020  
**Epic:** [EP-006 — Kanban Board](EPIC.md)  
**Phase:** 2  
**Priority:** Medium  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **drag a task card from one column to another**, so that **I can update its status without leaving the board**.

---

## Acceptance Criteria

- [ ] Tasks can be dragged from one column and dropped on another
- [ ] On drop, the task's status is updated immediately in the UI
- [ ] The status change is persisted to the database
- [ ] If the save fails, the card snaps back to its original column with an error flash
- [ ] Works on desktop (mobile drag-and-drop is a nice-to-have)

---

## Technical Tasks

### JavaScript Hook
- [ ] Create `assets/js/hooks/sortable.js` using the browser's native drag events (or a minimal library like SortableJS)
- [ ] Hook sends a `phx-hook` event to the LiveView with `{task_id, new_status}` on drop
- [ ] Register the hook in `assets/js/app.js`

### Web Layer (LiveView)
- [ ] Add `phx-hook="Sortable"` to each column element in `BoardLive`
- [ ] Handle `"task_moved"` event in `BoardLive.handle_event/3`
  - [ ] Call `Tasks.update_status/2`
  - [ ] On `{:ok, _}`: update socket assigns optimistically
  - [ ] On `{:error, _}`: push a JS command to revert the card, add flash error

### Tests
- [ ] LiveView: `handle_event("task_moved", ...)` updates task status
- [ ] LiveView: invalid status returns error response

### Documentation
- [ ] `@doc` on the `handle_event/3` clause for `"task_moved"`
- [ ] Comment in `sortable.js` explaining the hook contract

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> This is the **only place in the MVP that needs custom JavaScript**. Keep it minimal.  
> LiveView hooks are the bridge between JS and the server. The JS side fires an event; the Elixir side handles it.  
> SortableJS (MIT licensed, ~4kb) is a good lightweight option: https://sortablejs.github.io/Sortable/
