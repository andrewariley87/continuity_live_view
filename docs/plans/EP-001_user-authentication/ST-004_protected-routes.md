# Story: Protected routes require authentication

**Story ID:** ST-004  
**Epic:** [EP-001 — User Authentication](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **developer**, I want **all app routes to require login**, so that **unauthenticated users cannot access any data**.

---

## Acceptance Criteria

- [ ] Visiting any `/projects`, `/tasks`, or `/sprints` route without a session redirects to `/login`
- [ ] After logging in, user is redirected back to the page they originally tried to visit
- [ ] The `current_user` is available in all protected controllers and templates
- [ ] The plug is defined once and reused — not duplicated per controller

---

## Technical Tasks

### Web Layer
- [ ] Create `ContinuityWeb.Plugs.RequireLogin` plug
  - [ ] Reads `user_id` from session
  - [ ] Loads user from DB and assigns to `conn.assigns.current_user`
  - [ ] If no session: stores requested path in session, redirects to `/login`
- [ ] Add plug to the `:browser` pipeline in `router.ex` for protected scopes
- [ ] Create a separate unprotected scope for `/login` and `/register`

### Tests
- [ ] Plug: unauthenticated request redirects to `/login`
- [ ] Plug: authenticated request assigns `current_user` and continues
- [ ] Plug: stores the originally requested path for post-login redirect

### Documentation
- [ ] `@moduledoc` on `ContinuityWeb.Plugs.RequireLogin`
- [ ] `@doc` on the `call/2` function
- [ ] Comment in `router.ex` explaining the two pipeline scopes

---

## Definition of Done

- [ ] All acceptance criteria met
- [ ] All technical tasks complete
- [ ] Tests written and passing
- [ ] `mix precommit` passes
- [ ] Code reviewed

---

## Notes

> **Rails comparison:** `before_action :authenticate_user!` in Rails → a plug in the Phoenix router pipeline. The key difference is the plug applies to a whole *scope* (group of routes) rather than each controller.
>
> ```elixir
> # router.ex
> scope "/", ContinuityWeb do
>   pipe_through [:browser, :require_login]  # ← all routes here are protected
>   resources :projects, ProjectController
> end
>
> scope "/", ContinuityWeb do
>   pipe_through :browser                    # ← login/register are public
>   get "/login", AuthController, :new
> end
> ```
