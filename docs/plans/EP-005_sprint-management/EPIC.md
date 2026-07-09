# Epic: Sprint Management

**Epic ID:** EP-005  
**Phase:** 2  
**Status:** ⬜ Not Started  
**Estimated Weeks:** 3–4

---

## Goal

> Allow users to create sprints, assign tasks to them, and move sprints through a planned → active → completed lifecycle.

---

## Stories in This Epic

| Story | Title | Status |
|-------|-------|--------|
| [ST-017](ST-017_manage-sprints.md) | User can create and manage sprints | ⬜ |
| [ST-018](ST-018_sprint-lifecycle.md) | User can start and complete a sprint | ⬜ |

---

## Out of Scope (deferred)

- Sprint burndown chart → Phase 3+
- Sprint velocity tracking → Phase 3+
- Moving incomplete tasks to next sprint → Phase 2.5

---

## Dependencies

- Depends on: [EP-002] — sprints belong to projects
- Depends on: [EP-003] — tasks are assigned to sprints

---

## Notes

> **Jira analogy:** A Sprint in Continuity = a Sprint in Jira Scrum. Only one sprint can be `active` per project at a time.  
> **Rails comparison:** Sprint lifecycle is a state machine. In Elixir we model this with an Ecto enum and explicit transition functions in the context module rather than a gem like AASM.
