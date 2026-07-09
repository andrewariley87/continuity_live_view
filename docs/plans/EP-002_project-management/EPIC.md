# Epic: Project Management

**Epic ID:** EP-002  
**Phase:** 1  
**Status:** ⬜ Not Started  
**Estimated Weeks:** 1–2

---

## Goal

> Allow users to create and manage projects, which serve as the top-level container for all tasks and sprints in Continuity.

---

## Stories in This Epic

| Story | Title | Status |
|-------|-------|--------|
| [ST-006](ST-006_create-project.md) | User can create a project | ⬜ |
| [ST-007](ST-007_view-projects.md) | User can view their projects | ⬜ |
| [ST-008](ST-008_edit-project.md) | User can edit a project | ⬜ |
| [ST-009](ST-009_delete-project.md) | User can delete a project | ⬜ |

---

## Out of Scope (deferred)

- Project member invitations → Phase 2
- Project-level permissions beyond owner/viewer → Phase 2
- Project archiving UI → Phase 2
- Project templates → Phase 3+

---

## Dependencies

- Depends on: [EP-001] — user must be authenticated to own a project
- Depends on: [EP-004] — database must be set up

---

## Notes

> **Rails comparison:** This is a standard Rails resource. The key difference is business logic lives in a `Continuity.Projects` context module, not on the `Project` model itself. The controller calls context functions; it doesn't touch `Repo` directly.
>
> **Jira analogy:** A Project in Continuity = a Project in Jira. It contains Issues (tasks) and Sprints.
