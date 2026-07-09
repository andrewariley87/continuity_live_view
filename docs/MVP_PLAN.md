# Continuity MVP Planning Document

## Executive Summary

Continuity MVP is a Jira-like project planning platform built with Phoenix/Elixir, focused on basic CRUD functionality for projects, tasks, and sprints. The MVP establishes the foundation for future AI agent orchestration, real-time collaboration, and enterprise integrations through careful architectural planning.

**Target Launch:** 8-10 weeks
**Team Size:** 1-2 developers  
**Success Metrics:** Basic task management working, agent communication layer functional

---

## MVP Scope

### ✅ In Scope

#### Core Features
- [ ] User authentication (session-based)
- [ ] Project management (Create, Read, Update, Delete)
- [ ] Work items/Tasks (CRUD with status tracking)
- [ ] Sprint management (CRUD)
- [ ] Task board/Kanban view
- [ ] Task comments (basic)
- [ ] User roles (admin, member, viewer)

#### Technical Features
- [ ] RESTful API for agents (basic endpoints)
- [ ] Agent registry (agent discovery)
- [ ] Basic agent communication (HTTP/Phoenix channels)
- [ ] Database with audit trail
- [ ] LiveView UI with Tailwind
- [ ] Docker deployment support

#### Infrastructure
- [ ] PostgreSQL database
- [ ] Oban background jobs (for future use)
- [ ] Phoenix PubSub (for future real-time)
- [ ] Docker Compose setup

### ❌ Out of Scope (Phase 2+)

- Real-time multi-user collaboration
- Live notifications/activity streams
- OAuth2/SAML authentication
- Webhooks and external integrations
- Plugin architecture
- Advanced workflow automation
- Team/permission management
- Reporting/analytics

---

## Technical Architecture

### Technology Stack

| Layer | Technology | Reason |
|-------|-----------|--------|
| **Backend** | Phoenix 1.7 + Elixir | Concurrency, fault-tolerance, scalability |
| **Frontend** | LiveView + Tailwind | Real-time ready, minimal JavaScript |
| **Database** | PostgreSQL 14+ | ACID compliance, JSONB, array support |
| **Job Queue** | Oban | PostgreSQL-based, reliable |
| **Agent Lifecycle** | GenServer | Standard pattern, easy debugging |
| **Caching** | ETS (in-process) | Simple for MVP, no external deps |
| **Auth** | Phoenix.Session | Session cookies, secure by default |
| **Testing** | ExUnit | Built-in Elixir testing framework |

### Architecture Diagram

```
┌─────────────────────────────────────────────────────┐
│              LiveView UI (Phoenix)                   │
│         Projects | Tasks | Sprints | Board           │
└──────────────────────┬──────────────────────────────┘
                       │
        ┌──────────────┴──────────────┐
        │                             │
   ┌────▼────┐                  ┌────▼────┐
   │ Session │                  │  API    │
   │  Auth   │                  │(Agents) │
   └────┬────┘                  └────┬────┘
        │                             │
        └──────────────┬──────────────┘
                       │
        ┌──────────────▼──────────────┐
        │    Phoenix.Router           │
        │    Controllers/Actions      │
        └──────────────┬──────────────┘
                       │
    ┌──────────────────┼──────────────────┐
    │                  │                  │
┌───▼───┐         ┌────▼────┐      ┌─────▼────┐
│ Ecto  │         │ GenServer│      │ Oban     │
│Models │         │ Managers │      │ Jobs     │
└───┬───┘         └────┬────┘      └─────┬────┘
    │                  │                  │
    └──────────────────┼──────────────────┘
                       │
                ┌──────▼──────┐
                │ PostgreSQL   │
                │ Database     │
                └──────────────┘
```

### Data Model (MVP)

```
Users
├── id (UUID)
├── email (unique)
├── password_hash
├── role (admin, member, viewer)
└── timestamps

Organizations
├── id (UUID)
├── name
├── owner_id (FK: users)
└── timestamps

Projects
├── id (UUID)
├── organization_id (FK: organizations)
├── name
├── description
├── status (active, archived)
└── timestamps

Sprints
├── id (UUID)
├── project_id (FK: projects)
├── name
├── start_date
├── end_date
├── status (planned, active, completed)
└── timestamps

Tasks (Work Items)
├── id (UUID)
├── project_id (FK: projects)
├── sprint_id (FK: sprints, nullable)
├── title
├── description
├── status (todo, in_progress, done)
├── priority (low, medium, high)
├── assignee_id (FK: users, nullable)
├── type (task, bug, feature)
├── story_points (integer, nullable)
└── timestamps

Comments
├── id (UUID)
├── task_id (FK: tasks)
├── user_id (FK: users)
├── content
├── edited (boolean)
└── timestamps

Agents (Registry)
├── id (UUID)
├── name (unique)
├── version
├── capabilities (JSONB array)
├── status (active, inactive)
├── created_by_user_id (FK: users)
└── timestamps
```

---

## Implementation Phases

### Phase 1: Foundation (Weeks 1-2)

#### Goals
- [ ] Database schema complete
- [ ] User authentication working
- [ ] Basic project CRUD
- [ ] Basic task CRUD

#### Deliverables
1. Database migrations
2. Ecto models and changesets
3. Authentication controller and views
4. Project management controllers
5. Task management controllers
6. Live view components for basic CRUD

#### Dependencies
- `ecto_sql`
- `pow` (user authentication - or built-in)
- `phoenix_live_view`

### Phase 2: Core Features (Weeks 3-5)

#### Goals
- [ ] Sprint management
- [ ] Task board/Kanban view
- [ ] Comments on tasks
- [ ] User assignments
- [ ] Task status tracking

#### Deliverables
1. Sprint CRUD with status management
2. Kanban board view (drag-drop with LiveView)
3. Comment system (create, read, edit)
4. Task filtering and sorting
5. User assignment workflow

#### Dependencies
- `live_view_utils` (if needed for drag-drop)

### Phase 3: Agent Foundation (Weeks 6-7)

#### Goals
- [ ] Agent registry system
- [ ] Basic agent API endpoints
- [ ] Agent communication flow
- [ ] Agent model and storage

#### Deliverables
1. Agent registration API
2. Agent discovery endpoints
3. Task assignment to agents
4. Agent status tracking
5. Basic agent action logging

#### New Database Tables
- Agents (registry)
- Agent_Actions (audit trail)

### Phase 4: Polish & Testing (Weeks 8-10)

#### Goals
- [ ] UI polish with TailwindCSS/DaisyUI
- [ ] Comprehensive testing
- [ ] Documentation
- [ ] Docker setup
- [ ] Deployment preparation

#### Deliverables
1. Complete UI styling
2. Responsive design
3. Unit and integration tests
4. API documentation
5. Docker Compose setup
6. Deployment guide

---

## File Structure

```
lib/
├── continuity/
│   ├── accounts/          # User management
│   ├── projects/          # Project domain
│   ├── tasks/             # Task domain
│   ├── sprints/           # Sprint domain
│   ├── agents/            # Agent system
│   │   ├── registry.ex    # Agent discovery
│   │   └── supervisor.ex  # Agent lifecycle
│   └── repo.ex            # Database module
│
├── continuity_web/
│   ├── controllers/
│   │   ├── page_controller.ex
│   │   ├── project_controller.ex
│   │   ├── task_controller.ex
│   │   ├── api/
│   │   │   └── agent_controller.ex
│   │   └── auth_controller.ex
│   │
│   ├── live/              # LiveView components
│   │   ├── dashboard_live.ex
│   │   ├── board_live.ex
│   │   └── task_live.ex
│   │
│   ├── components/        # Reusable components
│   │   ├── task_card.ex
│   │   ├── sprint_selector.ex
│   │   └── user_selector.ex
│   │
│   └── templates/         # HTML templates
│
├── continuity_web.ex      # Phoenix module
└── continuity.ex          # Main app module

test/
├── continuity/
│   ├── accounts_test.exs
│   ├── projects_test.exs
│   └── tasks_test.exs
│
└── continuity_web/
    ├── controllers/
    │   ├── project_controller_test.exs
    │   └── auth_controller_test.exs
    │
    └── live/
        └── dashboard_live_test.exs

docs/
├── ARCHITECTURE_DECISIONS.md      # ✅ Created
├── AUTH_ROADMAP.md               # ✅ Created
├── REALTIME_COLLABORATION_ROADMAP.md  # ✅ Created
├── EXTENSIBILITY_ROADMAP.md      # ✅ Created
├── MVP_PLAN.md                   # ✅ This file
├── API_ENDPOINTS.md              # TODO: Create
├── DATABASE_SCHEMA.md            # TODO: Create
└── SETUP_GUIDE.md                # TODO: Create
```

---

## API Endpoints (MVP)

### Authentication
```
POST   /login              # Login with email/password
POST   /logout             # Logout
POST   /signup             # Register new user
```

### Projects
```
GET    /api/v1/projects           # List all projects
POST   /api/v1/projects           # Create project
GET    /api/v1/projects/:id       # Get project details
PATCH  /api/v1/projects/:id       # Update project
DELETE /api/v1/projects/:id       # Delete project
```

### Tasks
```
GET    /api/v1/tasks              # List all tasks (filterable)
POST   /api/v1/tasks              # Create task
GET    /api/v1/tasks/:id          # Get task details
PATCH  /api/v1/tasks/:id          # Update task
DELETE /api/v1/tasks/:id          # Delete task
POST   /api/v1/tasks/:id/comments # Add comment
```

### Sprints
```
GET    /api/v1/sprints            # List sprints
POST   /api/v1/sprints            # Create sprint
GET    /api/v1/sprints/:id        # Get sprint details
PATCH  /api/v1/sprints/:id        # Update sprint
DELETE /api/v1/sprints/:id        # Delete sprint
```

### Agents (New in Phase 3)
```
GET    /api/v1/agents             # List available agents
POST   /api/v1/agents             # Register new agent
GET    /api/v1/agents/:id         # Get agent details
POST   /api/v1/agents/:id/assign  # Assign task to agent
```

---

## Testing Strategy

### Unit Tests
- Model tests (changesets, validations)
- Business logic tests (domain functions)
- Helper function tests

### Integration Tests
- Controller/action tests
- API endpoint tests
- Full workflow tests (create project → create task → update)

### LiveView Tests
- Component rendering
- Event handling
- State updates

### Coverage Target
- **MVP Target**: 60% code coverage
- **Phase 2 Target**: 75%+

### Test Tools
- `ExUnit` (built-in)
- `Ecto.Changeset` testing
- `LiveViewTest` module

---

## Security Considerations

### Current (MVP)
- [x] HTTPS enforcement in production
- [x] Secure session cookies (HttpOnly, SameSite)
- [x] Password hashing with bcrypt
- [x] CSRF protection (Phoenix plug)
- [x] SQL injection prevention (Ecto parameterized queries)
- [x] XSS prevention (LiveView template escaping)

### Phase 2+
- [ ] OAuth2 integration
- [ ] API rate limiting
- [ ] Webhook HMAC signing
- [ ] Agent token management
- [ ] Permission-based access control

---

## Deployment

### Docker (MVP)
- Single container with Phoenix app
- PostgreSQL in separate container
- Volume for persistent data
- Environment variables for config

### Deployment Targets (Phase 2+)
- Fly.io
- Digital Ocean
- AWS ECS
- Self-hosted with Docker Swarm/Kubernetes

---

## Success Criteria

### MVP Launch Criteria
- [x] All core CRUD operations working
- [x] User authentication functional
- [x] Basic UI complete
- [x] Database schema finalized
- [x] Docker deployment working
- [x] Documentation complete
- [x] 60%+ test coverage

### Post-Launch Metrics
- Time to create a task: <10 seconds
- Load time for dashboard: <1 second
- API response time: <200ms average
- Uptime target: 99.5%

---

## Known Unknowns & Future Decisions

### Phase 2
- Real-time sync strategy (lock-based vs CRDT)
- Notification delivery mechanism
- Caching strategy (ETS vs Redis)

### Phase 3+
- OAuth2 provider selection
- Webhook retry strategy
- Plugin sandboxing approach
- GraphQL adoption timeline

---

## Related Documentation

- **ARCHITECTURE_DECISIONS.md** - Detailed technical decisions
- **AUTH_ROADMAP.md** - Authentication strategy and evolution
- **REALTIME_COLLABORATION_ROADMAP.md** - Future real-time features
- **EXTENSIBILITY_ROADMAP.md** - Integration and plugin plans

---

## Timeline Summary

```
Week 1-2: Foundation (DB, Auth, Project/Task CRUD)
Week 3-5: Core Features (Sprints, Board, Comments)
Week 6-7: Agent Foundation (Registry, API)
Week 8-10: Polish & Testing

Total: 10 weeks to MVP launch
```

---

## Notes

- This MVP is deliberately focused on stability and simplicity
- Agent orchestration features come in Phase 2+
- All future features have detailed planning documents
- Architecture is designed for incremental enhancement
- Team should have Elixir/Phoenix experience

---

## Approvals & Sign-Offs

- [ ] Product Owner
- [ ] Tech Lead
- [ ] Team

---

## Change Log

| Date | Author | Change |
|------|--------|--------|
| 2026-07-06 | Planning Team | Initial MVP plan created |

