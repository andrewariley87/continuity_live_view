# Extensibility & Integration Roadmap

## Current: MVP Phase (Basic Agent APIs)

### MVP Capabilities
- REST API endpoints for agents to:
  - Read tasks/projects
  - Create/update tasks
  - Post comments/status updates
  - Retrieve agent registry info
- Simple JSON request/response format
- Direct HTTP or Phoenix channel communication

### MVP Limitations
- No webhook support
- No plugin system
- No external integrations
- No API versioning strategy
- Limited error handling for agents

---

## Phase 2: REST API & API Versioning

### Goal
Provide stable, versioned API for agent communication

### Architecture
```
Agent → /api/v1/tasks → Controller → Domain Logic → Response
```

### Implementation

#### 1. API Structure
```elixir
# Routes
scope "/api/v1", ContinuityWeb.API.V1 do
  pipe_through :agent_auth
  
  resources :tasks, TaskController, only: [:index, :show, :create, :update]
  resources :projects, ProjectController, only: [:index, :show]
  resources :agents, AgentController, only: [:index, :show]
end
```

#### 2. Agent Authentication
```elixir
# Middleware for API authentication
# Uses session for user access OR agent tokens
def agent_auth(conn, _opts) do
  case get_req_header(conn, "authorization") do
    ["Bearer " <> token] -> authenticate_agent(conn, token)
    [] -> authenticate_user(conn)  # Session-based
  end
end
```

#### 3. Response Format
```json
{
  "data": {
    "id": "task-123",
    "title": "Fix login bug",
    "status": "in_progress",
    "assignees": ["agent:code-analyzer-v1"]
  },
  "meta": {
    "version": "1.0",
    "timestamp": "2026-07-06T10:30:00Z"
  }
}
```

#### 4. API Documentation
- Use OpenAPI/Swagger with `ex_doc` and `open_api_spex`
- Auto-generated from schema definitions
- Interactive API explorer at `/api/docs`

### Dependencies
- `open_api_spex` for schema definition
- `plug` for authentication middleware

---

## Phase 3: Webhooks & Event System

### Goal
Trigger external systems when events occur

### Architecture
```
Event → Webhook Queue → HTTP POST → External System
```

### Implementation

#### 1. Webhook Configuration
```elixir
# Webhooks table
- id (UUID)
- name (string)
- url (encrypted string)
- events (JSONB array: ["task:created", "task:updated"])
- active (boolean)
- created_by_user_id (FK)
- secret_token (encrypted, for HMAC signing)
```

#### 2. Webhook Manager (GenServer)
```elixir
# Responsibilities
- Register/deregister webhooks
- Enqueue webhook deliveries
- Handle retries with exponential backoff
- Track delivery success/failure
```

#### 3. Event Publishing
```elixir
# When task is created
Task.create!(task_params)
|> broadcast_event(:task_created)

# Broadcast function
def broadcast_event(resource, event_type) do
  Webhook.trigger_for_event(event_type, resource)
end
```

#### 4. Webhook Payload
```json
{
  "event": "task:created",
  "timestamp": "2026-07-06T10:30:00Z",
  "data": {
    "id": "task-123",
    "title": "New feature",
    "project_id": "proj-456"
  }
}
```

#### 5. Webhook Delivery
```elixir
# Oban job for delivery
defmodule Continuity.Jobs.DeliverWebhook do
  use Oban.Worker, queue: :webhooks, max_attempts: 5
  
  def perform(%Job{args: %{"webhook_id" => webhook_id, "event_data" => data}}) do
    webhook = Webhook.get!(webhook_id)
    {:ok, _response} = Http.post(webhook.url, webhook_payload(webhook, data))
  end
end
```

#### 6. Webhook Admin UI
- Dashboard showing webhooks and delivery history
- Manual webhook trigger for testing
- Delivery logs with response codes/bodies

### Supported Events (Phase 3)
- `task:created`, `task:updated`, `task:deleted`
- `project:created`, `project:updated`
- `sprint:created`, `sprint:started`, `sprint:ended`
- `agent:started_work`, `agent:completed_work`, `agent:failed`

---

## Phase 4: Plugin Architecture

### Goal
Allow developers to extend Continuity with custom integrations

### Architecture
```
Plugin → Plugin Manager → Hooks/Events → Core System
```

### Implementation Strategy

#### 1. Plugin Structure
```elixir
# Example plugin
defmodule Plugins.Slack do
  use Continuity.Plugin
  
  def manifest do
    %{
      name: "Slack Integration",
      version: "1.0.0",
      hooks: [:on_task_created, :on_task_assigned]
    }
  end
  
  def on_task_created(task) do
    SlackClient.notify_channel("#engineering", "New task: #{task.title}")
  end
end
```

#### 2. Plugin Registry
```elixir
# Plugins table
- id (UUID)
- name (string)
- module_name (string)
- version (string)
- enabled (boolean)
- config (JSONB)
- created_at
```

#### 3. Hook System
```elixir
# Define available hooks
defmodule Continuity.Hooks do
  def on_task_created(task) do
    Plugin.Registry.call(:on_task_created, [task])
  end
  
  def on_task_assigned(task, user) do
    Plugin.Registry.call(:on_task_assigned, [task, user])
  end
end

# In domain logic
defmodule Task do
  def create(attrs) do
    task = %Task{} |> changeset(attrs) |> Repo.insert!()
    Hooks.on_task_created(task)  # Plugins run here
    task
  end
end
```

#### 4. Plugin Configuration
```elixir
# config/config.exs
config :continuity, :plugins, [
  Plugins.Slack,
  Plugins.GitHubSync,
  Plugins.SlackNotifications
]
```

#### 5. Plugin Marketplace
- Directory of community plugins
- Version management
- Installation UI
- Rating/review system

### Built-in Integration Plugins (Phase 4)
- GitHub: Sync issues, auto-link PRs
- Slack: Notifications, commands
- Discord: Team notifications
- Linear: Two-way sync

### Hooks Available
- `on_task_created`, `on_task_updated`, `on_task_deleted`
- `on_project_created`, `on_project_archived`
- `on_agent_started`, `on_agent_completed`, `on_agent_failed`
- `on_sprint_started`, `on_sprint_ended`

---

## Phase 5: Advanced Integration Features

### 1. Custom Agent Development SDK
```elixir
# SDK for building custom agents
defmodule MyCustomAgent do
  use Continuity.Agent
  
  def spec do
    %{
      name: "My Analysis Agent",
      capabilities: [:analyze_code, :suggest_improvements]
    }
  end
  
  def analyze_code(source_code) do
    # Custom logic
  end
end
```

### 2. Agent Marketplace
- Publish custom agents
- Version management
- Dependency management
- Dependency resolution

### 3. GraphQL API
- Alternative to REST API
- Query only needed fields
- Better for complex data fetching
- Library: `absinthe`

### 4. Embedded Continuity
- Widget for embedding tasks/boards in other sites
- Iframe-based or Web Component
- Synced updates with parent site

---

## API Standards

### Request Format
```http
POST /api/v1/tasks
Authorization: Bearer agent_token_xxxxx
Content-Type: application/json

{
  "task": {
    "title": "Add authentication",
    "description": "Implement OAuth2",
    "project_id": "proj-123"
  }
}
```

### Response Format
```json
{
  "data": {
    "id": "task-456",
    "title": "Add authentication",
    "status": "pending",
    "created_at": "2026-07-06T10:30:00Z"
  },
  "meta": {
    "api_version": "1.0",
    "request_id": "req-789"
  }
}
```

### Error Handling
```json
{
  "errors": [
    {
      "status": 400,
      "code": "VALIDATION_ERROR",
      "message": "Invalid project_id",
      "details": {
        "field": "project_id",
        "value": "invalid"
      }
    }
  ]
}
```

---

## Rate Limiting

### Tiers
- **Free agents**: 100 requests/minute
- **Standard agents**: 1,000 requests/minute  
- **Enterprise agents**: 10,000 requests/minute

### Implementation
```elixir
# Rate limiter using GenServer
defmodule Continuity.RateLimiter do
  def check_limit(agent_id, tier) do
    {:ok, remaining} | {:error, :rate_limit_exceeded}
  end
end
```

---

## Migration Path

```
MVP Phase 1
├── Basic REST endpoints
└── Direct HTTP communication

Phase 2 (Month 2)
├── Versioned API (/api/v1)
├── API documentation
└── Agent authentication tokens

Phase 3 (Month 3)
├── Webhook system
├── Event triggering
└── Webhook admin UI

Phase 4 (Month 4-5)
├── Plugin architecture
├── Built-in integrations
├── Plugin marketplace
└── Custom agent SDK

Phase 5 (Month 6+)
├── GraphQL API
├── Advanced integrations
├── Embedded widgets
└── Agent marketplace
```

---

## Testing Strategy

### Phase 2: API Testing
- Integration tests for all endpoints
- Agent authentication tests
- Response format validation

### Phase 3: Webhook Testing
- Webhook delivery retry logic
- HMAC signature verification
- Payload validation

### Phase 4: Plugin Testing
- Plugin loading/unloading
- Hook execution
- Plugin isolation (one plugin error doesn't break others)

---

## Security Considerations

- **API Key Rotation**: Plan strategy for rotating agent tokens
- **Rate Limiting**: Prevent abuse of API
- **Webhook Signing**: Use HMAC-SHA256 to sign payloads
- **Plugin Sandboxing**: Isolate plugins to prevent code injection
- **Data Access**: Respect project/task permissions in APIs

---

## Related Issues & PRs
- [ ] TODO: Create when implementing Phase 2

## Notes
- Prioritize REST API stability over feature richness
- Plan for API versioning strategy early
- Consider caching for frequently-accessed endpoints
- Document breaking changes clearly

