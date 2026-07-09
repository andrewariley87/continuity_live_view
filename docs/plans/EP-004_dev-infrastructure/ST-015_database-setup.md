# Story: Database schema and migrations set up

**Story ID:** ST-015  
**Epic:** [EP-004 — Dev Infrastructure](EPIC.md)  
**Phase:** 1  
**Priority:** High  
**Status:** ⬜ Not Started

---

## User Story

> As a **developer**, I want **all database tables and indexes created via migrations**, so that **every other story has the data layer it needs**.

---

## Acceptance Criteria

- [ ] `mix ecto.create && mix ecto.migrate` runs without errors
- [ ] All tables exist with correct columns and types
- [ ] All foreign key constraints are in place
- [ ] All indexes are created
- [ ] Rollback (`mix ecto.rollback`) works cleanly

---

## Technical Tasks

### Migrations (create in this order due to FK dependencies)
- [ ] `create_users` — `email`, `password_hash`, `name`, `role`, timestamps
- [ ] `create_projects` — `name`, `description`, `status`, `owner_id` (FK → users), timestamps
- [ ] `create_sprints` — `name`, `status`, `start_date`, `end_date`, `project_id` (FK → projects), timestamps
- [ ] `create_tasks` — `title`, `description`, `status`, `project_id` (FK → projects), `sprint_id` (FK → sprints, nullable), timestamps
- [ ] `create_comments` — `content`, `task_id` (FK → tasks), `user_id` (FK → users), timestamps
- [ ] `create_agents` — `name`, `version`, `capabilities` (JSONB), `status`, timestamps

### Indexes
- [ ] `unique_index(:users, [:email])`
- [ ] `unique_index(:projects, [:name, :owner_id])`
- [ ] `index(:tasks, [:project_id])`
- [ ] `index(:tasks, [:sprint_id])`
- [ ] `index(:comments, [:task_id])`

### Verification
- [ ] Run `mix ecto.migrate` — no errors
- [ ] Run `mix ecto.rollback --all` — no errors
- [ ] Run `mix ecto.migrate` again — clean

---

## Definition of Done

- [ ] All migrations run cleanly
- [ ] Rollback works
- [ ] `mix precommit` passes

---

## Notes

> **Rails comparison:** Same concept as `db/migrate/` in Rails. The syntax is almost identical.  
> Order matters — create parent tables before child tables (e.g., `users` before `projects`).  
> Use `on_delete: :delete_all` in schemas (not migrations) for cascade deletes.
