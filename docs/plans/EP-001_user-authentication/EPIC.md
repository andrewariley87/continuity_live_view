# Epic: User Authentication

**Epic ID:** EP-001  
**Phase:** 1  
**Status:** ⬜ Not Started  
**Estimated Weeks:** 1–2

---

## Goal

> Allow users to securely create accounts, log in, log out, and be assigned roles so that access to Continuity is controlled.

---

## Stories in This Epic

| Story | Title | Status |
|-------|-------|--------|
| [ST-001](ST-001_user-registration.md) | User can register with email/password | ⬜ |
| [ST-002](ST-002_user-login.md) | User can log in | ⬜ |
| [ST-003](ST-003_user-logout.md) | User can log out | ⬜ |
| [ST-004](ST-004_protected-routes.md) | Protected routes require authentication | ⬜ |
| [ST-005](ST-005_user-roles.md) | Admin can manage user roles | ⬜ |

---

## Out of Scope (deferred)

- OAuth2 / GitHub / Google login → see `AUTH_ROADMAP.md` Phase 2
- SAML / SSO → Phase 4
- AI agent token service → Phase 3
- Password reset / forgot password → Phase 2

---

## Dependencies

- Depends on: [EP-004] — database must be set up first
- Blocked by: nothing

---

## Notes

**Rails comparison:**  
Rails uses Devise for auth. Phoenix uses session-based auth with plugs.  
- `before_action :authenticate_user!` → `plug :require_login`  
- `current_user` → `conn.assigns.current_user`  
- `session[:user_id]` → `get_session(conn, :user_id)`

See `docs/RAILS_TO_PHOENIX_GUIDE.md` → Authentication section.
