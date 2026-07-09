# Continuity Project Planning Summary

## 📋 Overview

You're building **Continuity**, a Jira-like project planning platform that orchestrates multiple AI agents to work on features, bugs, and other work items. The strategy is to build a solid MVP foundation with basic CRUD functionality, then incrementally add sophisticated features.

---

## 🎯 Vision

```
Phase 1 (MVP): Basic project planning with manual task management
    ↓
Phase 2: Real-time collaboration, notifications, activity streams
    ↓
Phase 3: Enterprise auth (OAuth2, SAML), advanced workflows
    ↓
Phase 4: Webhook integrations, plugin architecture, agent marketplace
    ↓
Phase 5+: GraphQL API, autonomous agent workflows, advanced analytics
```

---

## 📁 Documentation Created

### 1. **ARCHITECTURE_DECISIONS.md** ⭐ START HERE
   - **GenServer vs Erlang OTP tradeoffs**: Recommends GenServer for MVP
   - **MVP scope breakdown**: What's in Phase 1 vs Phase 2+
   - **Caching strategy**: Postgres → Redis upgrade path
   - **Tech stack summary**: All decisions in one table

### 2. **MVP_PLAN.md** ⭐ IMPLEMENTATION GUIDE
   - **10-week timeline** with 4 implementation phases
   - **File structure** for the project
   - **Data model** with Ecto schemas
   - **API endpoints** for agents and users
   - **Success criteria** for launch

### 3. **AUTH_ROADMAP.md**
   - **Phase 1**: Session-based auth (simple, Phoenix native)
   - **Phase 2**: OAuth2 (GitHub, Google, Microsoft)
   - **Phase 3**: Agent token service (separate auth for AI)
   - **Phase 4**: SAML/LDAP (enterprise SSO)

### 4. **REALTIME_COLLABORATION_ROADMAP.md**
   - **Phase 2**: Notifications via PubSub (no new infra needed)
   - **Phase 3**: Multi-user editing with lock-based approach
   - **Phase 4**: Activity streams showing all changes
   - **Future**: CRDT or operational transformation if needed

### 5. **EXTENSIBILITY_ROADMAP.md**
   - **Phase 2**: REST API with versioning
   - **Phase 3**: Webhooks for external integrations
   - **Phase 4**: Plugin architecture for custom code
   - **Phase 5**: GraphQL API, agent SDK, marketplace

---

## 🔑 Key Architecture Decisions

### Why GenServer?
✅ Standard Phoenix pattern  
✅ Easy to debug and reason about  
✅ Fault-tolerant via supervision trees  
✅ Sufficient for agent lifecycle management  
❌ Slightly more overhead than raw OTP  

### Why PostgreSQL for Caching (MVP)?
✅ Single source of truth  
✅ No additional infrastructure  
✅ Easier to inspect and debug  
✅ ACID transactions  
❌ Slower than Redis for real-time  

**Upgrade path**: ETS (in-process) → Redis (Phase 2)

### Why Session-Based Auth?
✅ Built into Phoenix  
✅ Secure by default  
✅ Good for MVP  
✅ No external dependencies  

**Evolution**: OAuth2 → Agent Token Service → Enterprise SSO

### Why Lock-Based Multi-User Editing?
✅ Simple to implement  
✅ Prevents conflicts  
✅ Good for knowledge work  
❌ Lower concurrency  

**Future**: Upgrade to CRDT if needed for simultaneous editing

---

## 📊 Implementation Timeline

```
MVP: 10 weeks
├── Weeks 1-2: Foundation (DB, Auth, CRUD)
├── Weeks 3-5: Core Features (Sprints, Board, Comments)
├── Weeks 6-7: Agent Foundation (Registry, API)
└── Weeks 8-10: Polish & Testing

Phase 2: 4-6 weeks (Month 3-4)
├── Real-time notifications
├── OAuth2 integration
└── Basic workflows

Phase 3: 4-6 weeks (Month 4-6)
├── Webhooks
├── Agent token service
└── Advanced workflows

Phase 4: 6-8 weeks (Month 6-8)
├── Plugin architecture
├── Integrations (Slack, GitHub, etc)
└── Agent marketplace

Phase 5+: Advanced features
├── GraphQL API
├── Autonomous workflows
└── Analytics & reporting
```

---

## 🚀 MVP Features (10 Weeks)

### Core Project Management
- ✅ User authentication (session-based)
- ✅ Projects (CRUD)
- ✅ Tasks/Work Items (CRUD with status)
- ✅ Sprints (CRUD)
- ✅ Task board (Kanban view)
- ✅ Comments on tasks
- ✅ User roles (admin, member, viewer)

### Agent Foundation
- ✅ Agent registry (discovery)
- ✅ Basic agent API endpoints
- ✅ Agent communication layer
- ✅ Task assignment to agents
- ✅ Agent status tracking

### Infrastructure
- ✅ PostgreSQL database with audit trail
- ✅ Oban job queue (for future use)
- ✅ Phoenix PubSub (for future real-time)
- ✅ LiveView UI + Tailwind/DaisyUI
- ✅ Docker Compose setup
- ✅ 60%+ test coverage

---

## 🔮 Intentional MVP Gaps (Planned for Phase 2+)

| Feature | Phase | Reason |
|---------|-------|--------|
| Real-time notifications | Phase 2 | Add after core is stable |
| Multi-user editing | Phase 3 | Complexity vs MVP value |
| OAuth2/SAML | Phase 2-3 | Not needed for initial launch |
| Webhooks | Phase 3 | Build core API first |
| Plugin system | Phase 4 | Let integration patterns emerge |
| GraphQL | Phase 5 | REST is sufficient initially |

---

## 💾 Technology Stack

| Component | Choice | Benefit |
|-----------|--------|---------|
| Framework | Phoenix 1.7 | Real-time ready, productive |
| Language | Elixir | Fault-tolerant, concurrent |
| Database | PostgreSQL | ACID, flexible, scalable |
| Frontend | LiveView + Tailwind | Minimal JS, fast development |
| Auth | Phoenix.Session | Secure, built-in |
| Jobs | Oban | PostgreSQL-based, reliable |
| Agents | GenServer | Standard pattern, debuggable |
| Caching | ETS (MVP) → Redis (Phase 2) | Simple progression |

---

## 📐 Database Schema (MVP)

```
Users → Organizations → Projects → Sprints → Tasks
        (1)                               ↓
        ├─ Agents                    Comments
        └─ Comments
```

**Key tables:**
- users (email, password_hash, role)
- organizations (owner, name)
- projects (org, name, status)
- sprints (project, dates, status)
- tasks (project, sprint, status, priority)
- comments (task, user, content)
- agents (registry, capabilities)

---

## 🤝 API Design

### For Users
```
POST /login
POST /logout
GET  /api/v1/projects
POST /api/v1/projects
PATCH /api/v1/projects/:id
GET  /api/v1/tasks
POST /api/v1/tasks
PATCH /api/v1/tasks/:id
```

### For Agents
```
GET /api/v1/agents           # Discover agents
POST /api/v1/agents          # Register agent
GET /api/v1/tasks            # List available tasks
POST /api/v1/tasks/:id/complete  # Mark task done
POST /api/v1/tasks/:id/comment   # Add status update
```

---

## ✅ Your Next Steps

1. **Review** the documentation files created:
   - ARCHITECTURE_DECISIONS.md
   - MVP_PLAN.md
   - AUTH_ROADMAP.md
   - REALTIME_COLLABORATION_ROADMAP.md
   - EXTENSIBILITY_ROADMAP.md

2. **Validate** the decisions:
   - Do you agree with GenServer over raw OTP?
   - Is 10-week timeline realistic?
   - Any features you'd move up from Phase 2 to MVP?
   - Any MVP features you'd remove?

3. **Prepare** to start implementation:
   - Create database migrations
   - Set up Ecto schemas
   - Build authentication system
   - Start with project CRUD

4. **Track** progress:
   - Use the MVP_PLAN.md phases as your roadmap
   - Reference ARCHITECTURE_DECISIONS.md for design questions
   - Check ROADMAP files when planning future phases

---

## 🎓 Key Principles

1. **Simple MVP**: CRUD operations only, no complexity
2. **Forward-compatible**: Architecture supports future features
3. **Documented future**: Every Phase 2+ feature has detailed plans
4. **Phoenix-first**: Leverage Elixir/Phoenix strengths
5. **Gradual enhancement**: Phase 2 → 3 → 4 → 5

---

## 📞 Quick Reference

**For MVP implementation details**: See `MVP_PLAN.md`  
**For architecture questions**: See `ARCHITECTURE_DECISIONS.md`  
**For future planning**: See the ROADMAP files  

---

Generated: July 6, 2026  
Status: Ready for Implementation ✅

