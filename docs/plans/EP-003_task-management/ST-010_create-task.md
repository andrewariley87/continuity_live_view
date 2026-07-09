# Story: User can create a task

**Story ID:** ST-010  
**Epic:** [EP-003 — Task Management](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **create a task in a project**, so that **I can track a piece of work**.

---

## Acceptance Criteria

- [ ] User can navigate to `/projects/:id/tasks/new`
- [ ] Form accepts `title` (required) and `description` (optional)
- [ ] Task is created with status `:todo` by default
- [ ] On success, redirect to the task's detail page
- [ ] On failure, re-render form with errors

---

## Technical Tasks

### Database
- [ ] Create `tasks` migration: `title`, `description`, `status`, `project_id`, timestamps
- [ ] `status` is an enum: `todo`, `in_progress`, `done`
- [ ] `project_id` FK with `on_delete: :delete_all`

### Business Logic
- [ ] Create `Continuity.Tasks.Task` schema and `changeset/2`
- [ ] Create `Continuity.Tasks` context
- [ ] Implement `Tasks.create_task/2` — takes `project`, `attrs`

### Web Layer
- [ ] Create `TaskController` with `new/2` and `create/2`
- [ ] Nest routes under projects: `GET /projects/:project_id/tasks/new`, `POST /projects/:project_id/tasks`

### Tests
- [ ] Add `task_fixture/2` to `test/support/fixtures.ex`:
  ```elixir
  def task_fixture(project, attrs \\ %{}) do
    {:ok, task} =
      attrs
      |> Enum.into(%{title: "Task #{System.unique_integer()}"})
      |> Continuity.Tasks.create_task(project, &1)
    task
  end
  ```
- [ ] Unit: `Task.changeset/2` validates title required, status default
- [ ] Unit: `Tasks.create_task/2` returns `{:ok, task}` / `{:error, changeset}`
- [ ] Controller: valid params create task and redirect
- [ ] Controller: invalid params re-render form

### Documentation
- [ ] `@moduledoc` on `Continuity.Tasks` and `Continuity.Tasks.Task`
- [ ] `@doc` + `@spec` on `create_task/2` and `changeset/2`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed
