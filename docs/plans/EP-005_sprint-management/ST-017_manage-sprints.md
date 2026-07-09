# Story: User can create and manage sprints

**Story ID:** ST-017  
**Epic:** [EP-005 — Sprint Management](EPIC.md)  
**Phase:** 2  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **create a sprint with a name and date range**, so that **I can plan a block of work**.

---

## Acceptance Criteria

- [ ] User can create a sprint with `name`, `start_date`, and `end_date`
- [ ] Sprint is created with status `:planned` by default
- [ ] `end_date` must be after `start_date`
- [ ] User can view a list of sprints for a project
- [ ] User can edit a sprint's name and dates while it is `:planned`
- [ ] User can assign tasks to a sprint from the task list or task detail page
- [ ] User can remove a task from a sprint (sets `sprint_id` back to `nil`)

---

## Technical Tasks

### Database
- [ ] Create `sprints` migration: `name`, `status` (enum), `start_date`, `end_date`, `project_id`, timestamps
- [ ] `sprint_id` already exists on `tasks` from ST-015 — verify it is nullable

### Business Logic
- [ ] Create `Continuity.Sprints.Sprint` schema and `changeset/2`
- [ ] Create `Continuity.Sprints` context
- [ ] `Sprints.create_sprint/2` — takes `project`, `attrs`
- [ ] `Sprints.update_sprint/2` — guard: only allowed when status is `:planned`
- [ ] `Sprints.list_sprints/1` — ordered by `start_date`
- [ ] `Sprints.assign_task/2` — sets `task.sprint_id`
- [ ] `Sprints.unassign_task/1` — sets `task.sprint_id` to `nil`

### Web Layer
- [ ] Create `SprintController` with `index`, `new`, `create`, `edit`, `update`
- [ ] Add nested routes under projects
- [ ] Task detail page: dropdown to assign to a sprint

### Tests
- [ ] Unit: `Sprint.changeset/2` validates end_date > start_date
- [ ] Unit: `Sprints.update_sprint/2` refuses update when sprint is `:active`
- [ ] Unit: `Sprints.assign_task/2` updates task's sprint_id
- [ ] Controller: CRUD actions work as expected

### Documentation
- [ ] `@moduledoc` on `Continuity.Sprints` and `Continuity.Sprints.Sprint`
- [ ] `@doc` + `@spec` on all public functions
- [ ] Document the status guard in `update_sprint/2`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed
