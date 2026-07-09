# Story: User can log in

**Story ID:** ST-002  
**Epic:** [EP-001 — User Authentication](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **registered user**, I want to **log in with my email and password**, so that **I can access my projects and tasks**.

---

## Acceptance Criteria

- [ ] User can navigate to `/login`
- [ ] Form accepts email and password
- [ ] Valid credentials log the user in and redirect to `/projects`
- [ ] Invalid credentials show a generic error ("Invalid email or password") — no hint as to which field is wrong
- [ ] After login, user's session persists across page refreshes
- [ ] Already logged-in users visiting `/login` are redirected to `/projects`

---

## Technical Tasks

### Business Logic
- [ ] Create `Accounts.authenticate_user/2` — returns `{:ok, user}` or `{:error, :invalid_credentials}`
- [ ] Never leak whether the email exists (same error for wrong email vs wrong password)

### Web Layer
- [ ] Add `new/2` (show form) and `create/2` (handle submit) to `AuthController`
- [ ] Add routes: `GET /login`, `POST /login`
- [ ] On success: `put_session(conn, :user_id, user.id)` then redirect
- [ ] On failure: re-render login form with flash error
- [ ] Add redirect-if-already-logged-in plug

### Tests
- [ ] Unit: `Accounts.authenticate_user/2` returns `{:ok, user}` with correct password
- [ ] Unit: returns `{:error, :invalid_credentials}` with wrong password
- [ ] Unit: returns `{:error, :invalid_credentials}` with unknown email (not `:not_found`)
- [ ] Controller: `POST /login` sets session and redirects
- [ ] Controller: `POST /login` with bad creds re-renders form with error

### Documentation
- [ ] `@doc` + `@spec` on `Accounts.authenticate_user/2`
- [ ] Document the deliberate security choice (generic error message)

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> **Security note:** Always return the same error for wrong email vs wrong password. This prevents user enumeration attacks.
>
> **Rails comparison:** `session[:user_id] = user.id` in Rails becomes `put_session(conn, :user_id, user.id)` in Phoenix — same concept, just explicit.
