# Story: User can view tasks in a project

**Story ID:** ST-011  
**Epic:** [EP-003 — Task Management](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **see all tasks in a project and view a task's details**, so that **I know what work exists**.

---

## Acceptance Criteria

- [ ] `/projects/:id/tasks` (or the project show page) lists all tasks in the project
- [ ] Each task shows: title, status badge, and a link to the detail page
- [ ] Clicking a task navigates to `/projects/:project_id/tasks/:id`
- [ ] Task detail shows: title, description, status, created date
- [ ] Empty state shown when there are no tasks yet

---

## Technical Tasks

### Business Logic
- [ ] Implement `Tasks.list_tasks/1` — takes `project`, returns tasks ordered by inserted_at
- [ ] Implement `Tasks.get_task!/2` — takes `project`, `task_id`; raises if not in that project

### Web Layer
- [ ] Add `index/2` and `show/2` to `TaskController`
- [ ] Create `index.html.heex` — task list with status badges and empty state
- [ ] Create `show.html.heex` — task detail page

### Tests
- [ ] Unit: `Tasks.list_tasks/1` only returns tasks belonging to the given project
- [ ] Unit: `Tasks.get_task!/2` raises for tasks in other projects
- [ ] Controller: renders task list and detail correctly

### Documentation
- [ ] `@doc` + `@spec` on `list_tasks/1` and `get_task!/2`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed
