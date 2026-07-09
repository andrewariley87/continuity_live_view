# Story: User can start and complete a sprint

**Story ID:** ST-018  
**Epic:** [EP-005 — Sprint Management](EPIC.md)  
**Phase:** 2  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **project member**, I want to **start and complete a sprint**, so that **I can mark a block of work as in progress or done**.

---

## Acceptance Criteria

- [ ] A `:planned` sprint has a "Start Sprint" button
- [ ] Only one sprint can be `:active` per project at a time — starting a second one is blocked with a clear error
- [ ] An `:active` sprint has a "Complete Sprint" button
- [ ] Completing a sprint sets status to `:completed` and records a `completed_at` timestamp
- [ ] A `:completed` sprint is read-only — no editing or reactivating
- [ ] Sprint status transitions: `planned → active → completed` only (no going backwards)

---

## Technical Tasks

### Business Logic
- [ ] `Sprints.start_sprint/2` — takes `user`, `sprint`; validates only one active sprint per project
- [ ] `Sprints.complete_sprint/1` — takes `sprint`; sets `completed_at`
- [ ] Both functions return `{:ok, sprint}` or `{:error, reason}`

### Web Layer
- [ ] Add `start/2` and `complete/2` actions to `SprintController`
- [ ] Add routes: `POST /projects/:project_id/sprints/:id/start` and `/complete`
- [ ] Show correct action button based on current sprint status
- [ ] Flash error when user tries to start a second active sprint

### Tests
- [ ] Unit: `start_sprint/2` returns `{:error, :already_active}` if one sprint is already active
- [ ] Unit: `complete_sprint/1` sets status and `completed_at`
- [ ] Unit: `start_sprint/2` on a completed sprint returns `{:error, :invalid_transition}`
- [ ] Controller: start and complete actions work end-to-end

### Documentation
- [ ] `@doc` + `@spec` on `start_sprint/2` and `complete_sprint/1`
- [ ] Document all valid and invalid transitions in the `Sprint` `@moduledoc`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> This is an explicit state machine without a library. Pattern matching makes transitions clean:
> ```elixir
> def start_sprint(%Sprint{status: :planned} = sprint), do: ...
> def start_sprint(%Sprint{}), do: {:error, :invalid_transition}
> ```
> **Rails comparison:** Like AASM or state_machine gem, but just plain functions with pattern matching — no magic.
