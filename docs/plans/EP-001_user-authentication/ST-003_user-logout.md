# Story: User can log out

**Story ID:** ST-003  
**Epic:** [EP-001 — User Authentication](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **logged-in user**, I want to **log out**, so that **my session is cleared and my account is secure**.

---

## Acceptance Criteria

- [ ] A "Log out" link/button is visible in the nav when logged in
- [ ] Clicking it clears the session completely
- [ ] User is redirected to `/login` after logout
- [ ] A flash message confirms "Logged out successfully"
- [ ] After logout, navigating back does not restore the session

---

## Technical Tasks

### Web Layer
- [ ] Add `delete/2` action to `AuthController`
- [ ] Add route: `DELETE /logout`
- [ ] Call `clear_session(conn)` — clears all session data
- [ ] Add logout link to the layout nav (visible when `@current_user` is set)

### Tests
- [ ] Controller: `DELETE /logout` clears session and redirects to `/login`
- [ ] Controller: after logout, visiting a protected route redirects to `/login`

### Documentation
- [ ] `@doc` on `AuthController.delete/2`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> **Rails comparison:** `reset_session` in Rails → `clear_session(conn)` in Phoenix.  
> Use `DELETE` verb for logout (semantically correct REST). Use a form with `method="delete"` or a LiveView button.
