# Real-Time Collaboration Roadmap

## Current: MVP Phase (No Real-Time Features)

### MVP Limitations
- Users see last-saved state only
- Manual refresh required for updates
- No live notifications
- No activity streams
- Single-user editing per session

### Why This Works for MVP
- Simpler implementation
- No WebSocket complexity
- Lower infrastructure requirements
- Sufficient for proof-of-concept
- Easy to baseline performance

---

## Phase 2: Real-Time Notifications

### Goal
Notify users of task changes without page refresh

### Architecture
```
Event → Oban Job → Push Notification → User Dashboard
```

### Implementation Components

#### 1. Event System
```elixir
# Publish events to PubSub
PubSub.broadcast("project:#{project_id}", {:task_updated, task})

# Subscribe in LiveView component
Phoenix.PubSub.subscribe(Continuity.PubSub, "project:#{project_id}")

# Handle events in LiveView
def handle_info({:task_updated, task}, socket) do
  {:noreply, assign(socket, :tasks, update_tasks(socket.assigns.tasks, task))}
end
```

#### 2. LiveView Integration
- Subscribe users to project/sprint channels
- Handle broadcasts in live components
- Update DOM in real-time
- Optional toast notifications

#### 3. Database Schema
```elixir
# Events table (optional, for audit trail)
- id (UUID)
- event_type (string: task_created, task_updated, etc)
- resource_type (string: task, project, sprint)
- resource_id (UUID)
- changes (JSONB: before/after values)
- user_id (FK)
- timestamp
```

### Dependencies
- `phoenix_pubsub` (already included)
- Optional: `toastui/react` for notifications

---

## Phase 3: Real-Time Multi-User Editing

### Goal
Multiple users editing same document simultaneously

### Architecture
```
User 1 Types → Operational Transformation → Broadcast → User 2 Updates
```

### Challenges
- **Conflict resolution**: Merging concurrent edits
- **Consistency**: All users seeing same state
- **Performance**: Fast feedback with many concurrent editors
- **Persistence**: Saving conflicted versions

### Implementation Strategy

#### Option A: Operational Transformation (OT)
- Each character edit is an operation
- Transforms concurrent operations
- Examples: Google Docs, Etherpad
- Library: Consider `ex_guard_rails` or custom implementation

**Pros:** Proven approach, good UX
**Cons:** Complex implementation, debugging difficulty

#### Option B: Conflict-free Replicated Data Type (CRDT)
- Automatically merge concurrent changes
- No central server needed for convergence
- Library: `yjs` (JavaScript) with Elixir bridge
- Examples: Figma, Atom Teletype

**Pros:** Simpler architecture, offline support
**Cons:** Different mental model, library maturity

#### Option C: Lock-Based Editing
- Single user can edit at a time
- Others see "locked by User X" indicator
- Automatic release on disconnect
- Simpler implementation

**Pros:** Simple, prevents conflicts
**Cons:** Lower collaboration, reduced throughput

### Recommended Approach
**Start with Option C (Lock-Based)** for Phase 3
- Lower complexity
- Sufficient for most workflows
- Can upgrade to CRDT in Phase 4

### Implementation

```elixir
# Locks table
- id (UUID)
- resource_type (task, description, etc)
- resource_id (UUID)
- user_id (FK)
- locked_at (timestamp)
- expires_at (timestamp)

# Lock Manager (GenServer)
- Acquire lock for user
- Release lock on save or timeout
- Broadcast lock status to interested users
```

#### Workflow
```
1. User opens task for editing
2. System attempts to acquire lock
3. If successful: User can edit, others see "locked"
4. User saves → Lock released
5. If timeout: Lock auto-released after 5 minutes
```

---

## Phase 4: Agent Activity Streams

### Goal
Users see complete history of task changes including agent actions

### Architecture
```
Agent Action → Event → Activity Stream → User Dashboard
```

### Components

#### 1. Activity Stream Schema
```elixir
# Activity table
- id (UUID)
- actor_type (string: user, agent)
- actor_id (UUID)
- action (string: created, updated, commented, etc)
- resource_type (string: task, project)
- resource_id (UUID)
- details (JSONB: what changed)
- timestamp
- visibility (string: public, private, agent_only)
```

#### 2. Agent-Specific Activities
```elixir
# Example agent activity
{
  actor_type: "agent",
  actor_id: "code-analyzer-v1",
  action: "analysis_completed",
  details: {
    issues_found: 3,
    suggestions: [...],
    complexity_score: 7.2
  }
}
```

#### 3. Activity Visibility Controls
- **Public**: All users see all activities
- **Private**: Only task owner sees agent-specific debugging info
- **Agent-Only**: Communication between agents (hidden from users)

#### 4. Real-Time Activity Feed
- LiveView component subscribing to activity channel
- Paginated historical view
- Filters: by actor, action, date range
- Search within activities

#### 5. Notifications from Activities
```elixir
# Notify user when agent finds critical issue
Activity.create!(...) → Notification.create! → LiveView update
```

### Implementation Timeline
- Start simple: Database-only activity log
- Add real-time feed in Phase 4b
- Add filtering/search in Phase 4c
- Add advanced analytics in Phase 5

---

## Data Model Evolution

### MVP
```elixir
# Minimal tracking
- tasks table (id, title, description, status, updated_at)
```

### Phase 2
```elixir
# Event publishing
- tasks table (id, title, description, status, updated_at)
- PubSub channels (no DB)
```

### Phase 3
```elixir
# Locks for editing
- tasks table (updated_at)
- locks table (resource_type, resource_id, user_id, expires_at)
```

### Phase 4+
```elixir
# Full activity tracking
- tasks table
- locks table
- activities table (actor_type, action, details, timestamp)
- activity_subscriptions table (user preferences)
```

---

## Infrastructure Considerations

### Phase 2
- No additional infrastructure
- Uses existing Phoenix PubSub

### Phase 3-4
- Consider Redis for PubSub if many projects
- Optional: Message queue for async event processing
- Database: Index activities table on (resource_id, timestamp)

### Performance Targets
- Activity updates: <100ms broadcast
- Live feed: <50ms UI update
- Notification delivery: <1s

---

## Testing Strategy

### Phase 2: Notification Testing
- Mock PubSub broadcasting
- Verify LiveView receives events
- Test subscription cleanup

### Phase 3: Lock Testing
- Concurrent lock requests
- Lock expiration and cleanup
- Broadcast of lock status changes

### Phase 4: Activity Stream Testing
- Activity creation
- Activity filtering
- Feed pagination
- Visibility rules

---

## Future Enhancements (Phase 5+)

- Analytics dashboard showing agent contributions
- Heatmaps of activity over time
- Machine learning on activity patterns
- Replay functionality to see task evolution
- Diff viewer for tracked changes

---

## Related Issues & PRs
- [ ] TODO: Create when implementing Phase 2

## Notes
- Lock timeout should be user-configurable
- Consider batch processing for high-volume agent activities
- Plan archival strategy for old activity records

