# Story: Test infrastructure set up

**Story ID:** ST-016  
**Epic:** [EP-004 — Dev Infrastructure](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **developer**, I want **a test setup with helpers and factories**, so that **writing tests for every story is fast and consistent**.

---

## Acceptance Criteria

- [ ] `mix test` runs and passes on a fresh clone
- [ ] A `DataCase` helper exists for context/schema tests (with DB sandbox)
- [ ] A `ConnCase` helper exists for controller/LiveView tests
- [ ] Factory functions exist for: `User`, `Project`, `Task`
- [ ] Tests are isolated — each test gets a fresh DB transaction

---

## Technical Tasks

### Test Helpers
- [ ] Verify `test/support/data_case.ex` exists (Phoenix generates this)
- [ ] Verify `test/support/conn_case.ex` exists (Phoenix generates this)
- [ ] Create `test/support/fixtures.ex` — simple factory functions (no external lib needed for MVP):
  ```elixir
  def user_fixture(attrs \\ %{}) do
    {:ok, user} = Accounts.create_user(Map.merge(%{email: "...", password: "..."}, attrs))
    user
  end
  ```
- [ ] Create fixtures for: `user_fixture/1`, `project_fixture/2`, `task_fixture/2`

### Configuration
- [ ] Confirm `config/test.exs` uses the test database
- [ ] Confirm `Ecto.Adapters.SQL.Sandbox` is set to `:manual` for async tests

### Verification
- [ ] Write one smoke test per fixture to confirm they work
- [ ] `mix test` passes with 0 failures

---

## Definition of Done

- [ ] `mix test` passes on fresh clone
- [ ] Fixtures cover User, Project, Task
- [ ] `mix precommit` passes

---

## Notes

> **Rails comparison:**  
> - `DataCase` ≈ `ActiveSupport::TestCase` with DB transactions  
> - `ConnCase` ≈ `ActionDispatch::IntegrationTest`  
> - `fixtures.ex` ≈ FactoryBot factories, but simpler  
>
> For MVP, plain fixture functions are enough. Consider `ex_machina` (the Elixir equivalent of FactoryBot) in Phase 2 if tests get complex.
