# Story: User can create a project

**Story ID:** ST-006  
**Epic:** [EP-002 — Project Management](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **logged-in user**, I want to **create a new project with a name and description**, so that **I have a place to organize my tasks**.

---

## Acceptance Criteria

- [ ] User can navigate to `/projects/new`
- [ ] Form accepts `name` (required) and `description` (optional)
- [ ] Project name must be unique per user
- [ ] On success, user is redirected to the new project's page
- [ ] On failure, form re-renders with errors

---

## Technical Tasks

### Database
- [ ] Create `projects` migration: `name`, `description`, `owner_id`, `status`, timestamps
- [ ] Add `unique_index` on `[:name, :owner_id]`

### Business Logic
- [ ] Create `Continuity.Projects.Project` schema and `changeset/2`
- [ ] Create `Continuity.Projects` context
- [ ] Implement `Projects.create_project/2` — takes `user`, `attrs`

### Web Layer
- [ ] Create `ProjectController` with `new/2` and `create/2`
- [ ] Add routes: `GET /projects/new`, `POST /projects`
- [ ] Redirect to `show` on success, re-render `new` on failure

### Tests
- [ ] Add `project_fixture/2` to `test/support/fixtures.ex`:
  ```elixir
  def project_fixture(user, attrs \\ %{}) do
    {:ok, project} =
      attrs
      |> Enum.into(%{name: "Project #{System.unique_integer()}"})
      |> Continuity.Projects.create_project(user, &1)
    project
  end
  ```
- [ ] Unit: `Project.changeset/2` validates name required, unique per owner
- [ ] Unit: `Projects.create_project/2` returns `{:ok, project}` / `{:error, changeset}`
- [ ] Controller: valid params create project and redirect
- [ ] Controller: invalid params re-render form with errors

### Documentation
- [ ] `@moduledoc` on `Continuity.Projects` and `Continuity.Projects.Project`
- [ ] `@doc` + `@spec` on `create_project/2` and `changeset/2`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed
