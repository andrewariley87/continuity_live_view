# Story: Admin can manage user roles

**Story ID:** ST-005  
**Epic:** [EP-001 — User Authentication](EPIC.md)  
**Phase:** 1  
**Priority:** Medium  
**Status:** ⬜ Not Started

---

## User Story

> As an **admin**, I want to **assign roles to users (admin, member, viewer)**, so that **I can control what each person can do in the system**.

---

## Acceptance Criteria

- [ ] Users have a `role` field: `:admin`, `:member`, `:viewer`
- [ ] New registrations default to `:member`
- [ ] An admin can change a user's role via the admin UI
- [ ] A viewer cannot create or edit projects/tasks (read-only)
- [ ] A member can create and edit their own projects/tasks
- [ ] An admin can do everything, including managing roles
- [ ] Non-admins visiting admin routes see a 403 / are redirected

---

## Technical Tasks

### Database
- [ ] Add `role` column to `users` table (enum: `admin`, `member`, `viewer`, default `member`)
- [ ] Create migration

### Business Logic
- [ ] Update `User.changeset/2` to include `role`
- [ ] Create `Accounts.update_user_role/2` — admin only
- [ ] Create `Authorization` module with helper functions:
  - [ ] `can_edit?(user, resource)` → boolean
  - [ ] `require_role!(conn, :admin)` → plug helper

### Web Layer
- [ ] Create `AdminController` with user listing and role update
- [ ] Add admin routes under a protected `:admin` scope
- [ ] Add `RequireAdmin` plug for the admin scope

### Tests
- [ ] Unit: role defaults to `:member` on registration
- [ ] Unit: `Authorization.can_edit?/2` returns correct values per role
- [ ] Controller: non-admin cannot access admin routes
- [ ] Controller: admin can update a user's role

### Documentation
- [ ] `@moduledoc` on `ContinuityWeb.Authorization`
- [ ] `@doc` on all public authorization functions
- [ ] Document the three roles and their permissions in `@moduledoc`

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> **Rails comparison:** Rails often puts authorization in `before_action` or uses Pundit/CanCanCan. In Phoenix, we keep it in a dedicated `Authorization` module and call it explicitly — clearer and easier to test.
>
> **Roles:** Keep it simple for MVP. Full RBAC (granular permissions) is Phase 3+ if needed.
