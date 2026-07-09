# Continuity Architecture Decisions

## 1. GenServer vs Erlang OTP: Tradeoffs Analysis

### GenServer (Recommended for MVP)

**Pros:**
- **Higher-level abstraction**: GenServer wraps OTP behaviors with a simpler, more intuitive API
- **Built for common patterns**: Handles `call`, `cast`, and `info` messages elegantly
- **Easier to reason about**: State management is explicit and straightforward
- **Better for application-level code**: Phoenix developers are already familiar with this pattern
- **Supervisor integration**: Works seamlessly with Phoenix supervision trees
- **Rich error handling**: Built-in error callbacks and restart strategies
- **Debugging**: Easier to debug and trace with standard tools

**Cons:**
- **Slight overhead**: Additional abstraction layer on top of raw processes
- **Less flexible for complex scenarios**: May require custom implementations for advanced patterns

**Best for:**
- Individual agent state management
- Agent lifecycle control
- Communication between agents
- Handling agent events and callbacks

### Raw Erlang OTP (Advanced)

**Pros:**
- **Maximum control**: Direct access to process primitives
- **Performance**: No abstraction overhead
- **Custom patterns**: Can implement any messaging pattern needed
- **Lightweight**: Minimal dependencies

**Cons:**
- **Steeper learning curve**: Requires deeper Erlang/OTP knowledge
- **More boilerplate**: Manual state management and pattern matching
- **Harder to maintain**: Less standardized code patterns
- **Debugging complexity**: Requires Erlang-specific debugging tools
- **Error handling**: Must implement restart logic manually

**Best for:**
- Performance-critical components
- Custom protocol implementations
- Low-level system integration

### Recommendation

**Use GenServer for MVP** because:
1. Phoenix/Elixir community standardizes on GenServer
2. Supervision trees integrate seamlessly with Phoenix
3. Sufficient for agent lifecycle and communication needs
4. Easier for team collaboration and maintenance
5. Can optimize with OTP patterns in Phase 2 if needed

---

## 2. MVP Scope: Basic CRUD + Future Planning

### MVP Features
- ✅ Create/Read/Update/Delete Projects
- ✅ Create/Read/Update/Delete Work Items (Tasks/Bugs/Features)
- ✅ Create/Read/Update/Delete Sprints
- ✅ Basic agent communication APIs
- ✅ Simple agent registry
- ✅ Session-based authentication
- ✅ Basic UI with LiveView

### Phase 2+ Features (Planned)
- Real-time multi-user editing
- Notifications system
- Agent activity streams
- Advanced workflow automation
- OAuth2/SAML integration
- Webhooks and extensions

---

## 3. Authentication Strategy

### MVP: Session-Based Auth
- Phoenix built-in session management
- Password-based login
- Basic user roles (admin, member, viewer)
- Session tokens stored in cookies

### Future Enhancements (See AUTH_ROADMAP.md)
- OAuth2 (GitHub, Google, Microsoft)
- SAML/SSO for enterprise
- AI agent token service (separate from user auth)
- Multi-factor authentication
- API token management

---

## 4. Caching & State Management Strategy

### Options Analysis

#### Option A: Postgres Only (Recommended for MVP)
**Approach:** All state in database with read-optimized queries

**Pros:**
- Single source of truth
- Easier debugging (inspect DB directly)
- Built-in ACID transactions
- No additional infrastructure
- Easier testing
- Automatic persistence and recovery

**Cons:**
- Slower for real-time queries
- More database load
- May need query optimization later
- Not ideal for high-frequency updates

**When to use:** MVP phase, predictable load patterns

#### Option B: Redis Caching Layer
**Approach:** Postgres for persistence, Redis for hot data

**Pros:**
- Sub-millisecond access times
- Reduced database load
- Excellent for real-time data (agent status, active sessions)
- Built-in pub/sub for notifications
- Ideal for future real-time features

**Cons:**
- Additional infrastructure
- Data consistency complexity
- Need cache invalidation strategy
- Requires monitoring/operations

**When to use:** Phase 2+, after identifying bottlenecks

#### Option C: ETS (Erlang Term Storage)
**Approach:** In-memory storage with Postgres backup

**Pros:**
- No external dependencies
- Very fast (in-process memory)
- Lightweight for moderate data volumes
- Good for distributed caching with Mnesia

**Cons:**
- Data lost on restart (without persistence)
- Limited to single node (without Mnesia)
- Memory constraints
- Not suitable for persistent data

**When to use:** Session caching, temporary computations

### Recommendation: Hybrid Approach

**MVP Phase:**
```
User Request → Postgres → ETS Cache (optional)
```

**Phase 2+:**
```
User Request → Redis (hot data) → Postgres → Distributed Cache
```

### Periodic Snapshots (Postgres Only)
**Approach:** Store snapshots of agent state at intervals

**Advantages:**
- Simple, no external deps
- Works well with Postgres JSONB columns
- Historical data for audit trails
- Easy to query with SQL

**Challenges:**
- Potential data loss between snapshots
- Inconsistent state during recovery
- Manual coordination needed
- Higher database load than targeted updates

**Better alternative:** Oban job queues handle async updates efficiently without needing manual snapshots.

---

## 5. Integration & Extensibility

### MVP
- Basic REST APIs for agents
- Simple agent discovery/registry
- Direct Phoenix channel communication

### Future Plans (See EXTENSIBILITY_ROADMAP.md)
- Webhook system for external integrations
- Plugin architecture for custom agents
- GraphQL API alongside REST
- Agent marketplace
- Custom integration builders

---

## Technology Stack Summary

| Component | Choice | Reason |
|-----------|--------|--------|
| Framework | Phoenix/Elixir | Concurrent, fault-tolerant, real-time ready |
| Database | PostgreSQL | ACID compliance, JSONB for flexible schema |
| Agent Lifecycle | GenServer | Standard pattern, easy to reason about |
| Job Queue | Oban | Built on Postgres, reliable background jobs |
| Caching (MVP) | Postgres + ETS | Simple, single source of truth |
| Caching (Phase 2) | Redis | Performance optimization, pub/sub |
| Frontend | LiveView + Tailwind | Real-time interactivity, minimal JS |
| Auth (MVP) | Phoenix Sessions | Built-in, secure, simple |
| Auth (Phase 2) | OAuth2 + Token Service | Enterprise needs, agent integration |

