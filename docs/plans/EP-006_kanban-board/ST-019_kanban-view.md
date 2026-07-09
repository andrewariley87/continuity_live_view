# Story: User can view tasks as a Kanban board

**Story ID:** ST-019  
**Epic:** [EP-006 — Kanban Board](EPIC.md)  
**Phase:** 2  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **see all tasks grouped into To Do, In Progress, and Done columns**, so that **I can see the state of work at a glance**.

---

## Acceptance Criteria

- [ ] Board accessible at `/projects/:id/board`
- [ ] Three columns: **To Do** (`todo`), **In Progress** (`in_progress`), **Done** (`done`)
- [ ] Each column shows the tasks with that status
- [ ] Each task card shows: title, assignee avatar (if set), priority badge (if set)
- [ ] Board is filterable by sprint via a dropdown
- [ ] Empty columns show a helpful empty state ("No tasks here")
- [ ] Board link visible in project navigation

---

## Technical Tasks

### Business Logic
- [ ] `Tasks.list_tasks_by_status/1` — takes `project`, returns tasks grouped: `%{todo: [], in_progress: [], done: []}`
- [ ] Accept optional `sprint_id` filter

### Web Layer
- [ ] Create `BoardLive` LiveView at `lib/continuity_web/live/board_live.ex`
- [ ] Mount: load tasks grouped by status
- [ ] Render three columns with task cards
- [ ] Sprint filter dropdown — `phx-change` triggers `handle_event("filter_sprint", ...)`
- [ ] Add `/projects/:id/board` route

### Tests
- [ ] Unit: `list_tasks_by_status/1` groups tasks correctly
- [ ] Unit: sprint filter returns only tasks in that sprint
- [ ] LiveView: board renders correct columns with tasks
- [ ] LiveView: sprint filter updates displayed tasks

### Documentation
- [ ] `@moduledoc` on `ContinuityWeb.BoardLive`
- [ ] `@doc` + `@spec` on `Tasks.list_tasks_by_status/1`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> This is a pure LiveView with no drag-and-drop yet (that's ST-020). Focus on getting the data and layout right first.  
> **Rails comparison:** There is no Rails equivalent — this is LiveView-specific. In Rails you'd need React or Turbo Streams to achieve this without a page reload.
