# Story: User can view their projects

**Story ID:** ST-007  
**Epic:** [EP-002 — Project Management](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **logged-in user**, I want to **see a list of my projects and view an individual project**, so that **I can navigate to my work**.

---

## Acceptance Criteria

- [ ] `/projects` shows all projects owned by the current user
- [ ] Projects are ordered by most recently updated
- [ ] Each project shows: name, description (truncated), task count
- [ ] Clicking a project navigates to `/projects/:id`
- [ ] The project detail page shows name, description, and a list of its tasks (empty state if none)
- [ ] Visiting `/projects/:id` for a project you don't own returns 404

---

## Technical Tasks

### Business Logic
- [ ] Implement `Projects.list_projects/1` — scoped to current user
- [ ] Implement `Projects.get_project!/2` — raises if not found or not owned by user

### Web Layer
- [ ] Add `index/2` and `show/2` to `ProjectController`
- [ ] Create `index.html.heex` — project list with empty state
- [ ] Create `show.html.heex` — project detail with task list placeholder
- [ ] Add routes: `GET /projects`, `GET /projects/:id`

### Tests
- [ ] Unit: `Projects.list_projects/1` only returns the current user's projects
- [ ] Unit: `Projects.get_project!/2` raises for projects belonging to other users
- [ ] Controller: `GET /projects` renders current user's projects
- [ ] Controller: `GET /projects/:id` for wrong user returns 404

### Documentation
- [ ] `@doc` + `@spec` on `list_projects/1` and `get_project!/2`
- [ ] Note the scope guard in `get_project!/2` docs

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> **N+1 gotcha:** When listing projects with task counts, use a single query with `count` rather than loading all tasks. See `docs/RAILS_TO_PHOENIX_GUIDE.md` for Ecto query examples.
