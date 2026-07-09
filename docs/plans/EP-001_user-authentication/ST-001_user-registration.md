# Story: User can register with email/password

**Story ID:** ST-001  
**Epic:** [EP-001 — User Authentication](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **visitor**, I want to **register with my email and password**, so that **I can access Continuity**.

---

## Acceptance Criteria

- [ ] Visitor can navigate to `/register`
- [ ] Form accepts email and password
- [ ] Password must be at least 6 characters
- [ ] Email must be a valid format
- [ ] Duplicate emails show a clear error message
- [ ] On success, user is logged in and redirected to the dashboard
- [ ] On failure, form re-renders with error messages pre-filled

---

## Technical Tasks

### Database
- [ ] Create `users` migration with `email`, `password_hash`, `name`, timestamps
- [ ] Add `unique_index` on `email`

### Business Logic
- [ ] Create `Continuity.Accounts.User` schema with `changeset/2`
- [ ] Validate `email` presence and format
- [ ] Validate `password` min length (6), hash on insert
- [ ] Create `Continuity.Accounts.create_user/1` context function

### Web Layer
- [ ] Create `ContinuityWeb.AuthController` with `new/2` and `create/2` actions
- [ ] Create registration form template
- [ ] Add routes: `GET /register`, `POST /register`
- [ ] On success: set session and redirect to `/projects`
- [ ] On failure: re-render form with changeset errors

### Test Infrastructure (one-time setup — do this first)
- [ ] Verify `test/support/data_case.ex` exists (Phoenix generates this — check, don't recreate)
- [ ] Verify `test/support/conn_case.ex` exists (Phoenix generates this — check, don't recreate)
- [ ] Create `test/support/fixtures.ex` with `user_fixture/1`:
  ```elixir
  def user_fixture(attrs \\ %{}) do
    {:ok, user} =
      attrs
      |> Enum.into(%{email: "user#{System.unique_integer()}@example.com", password: "password123"})
      |> Continuity.Accounts.create_user()
    user
  end
  ```

### Tests
- [ ] Unit: `User.changeset/2` validates email, password, uniqueness
- [ ] Unit: `Accounts.create_user/1` returns `{:ok, user}` / `{:error, changeset}`
- [ ] Controller: `POST /register` with valid params creates user and redirects
- [ ] Controller: `POST /register` with invalid params re-renders form

### Documentation
- [ ] `@moduledoc` on `Continuity.Accounts` and `Continuity.Accounts.User`
- [ ] `@doc` + `@spec` on `create_user/1` and `changeset/2`
- [ ] Examples in `@doc` showing success and failure cases

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> **Rails comparison:** This replaces `rails generate devise User`. Instead of Devise magic, we write explicit changesets and controller actions — which is actually clearer once you see it.
>
> Password hashing: use `Bcrypt` or Elixir's built-in `:crypto`. See `docs/COMPLETE_WORKFLOW_EXAMPLE.md` for a full code walkthrough of this exact feature.
