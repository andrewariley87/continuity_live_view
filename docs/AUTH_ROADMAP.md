# Authentication & Authorization Roadmap

## Current: MVP Phase (Session-Based Auth)

### Implementation
- Phoenix `Pow` library for user management
- Session-based authentication with secure cookies
- Basic role system: `admin`, `member`, `viewer`
- Password hashing with bcrypt

### User Flows
```
Login → Session Cookie → User Context in Assigns
```

---

## Phase 2: OAuth2 & SSO Integration

### Planned Support
- **GitHub OAuth2** - Developer-focused integration
- **Google OAuth2** - General user authentication
- **Microsoft/Azure AD** - Enterprise support

### Architecture
```
User → OAuth Provider → Callback → Session → Dashboard
```

### Implementation Notes
- Use `ueberauth` library for OAuth handling
- Store OAuth tokens securely for future API calls
- Link OAuth identity to local user accounts
- Support multiple OAuth providers per user

### Database Schema Addition
```elixir
# New fields on users table
- oauth_provider: string (github, google, microsoft)
- oauth_uid: string
- oauth_token: encrypted string
- oauth_refresh_token: encrypted string (if applicable)
```

---

## Phase 3: AI Agent Token Service

### Goal
Enable AI agents to authenticate without human user credentials.

### Architecture
```
Agent → Agent Token Service → Verify → Agent Context
```

### Key Components

#### 1. Agent Tokens
- Separate token system from user authentication
- API key format: `agent_xxx_yyyyy`
- Scoped permissions: `read:tasks`, `write:tasks`, `execute:agent`, etc.
- Rate limiting and quota enforcement

#### 2. Agent Token Service
- Separate Elixir service or module
- Token validation middleware
- Audit logging of agent actions
- Token rotation support

#### 3. Multi-Agent Authorization
- Agent-to-agent permission verification
- Delegation tokens for orchestrated workflows
- Audit trail for all agent interactions

### Database Schema Addition
```elixir
# Agent tokens table
- id (UUID)
- agent_id (FK to agents table)
- token_hash (encrypted)
- scopes (JSONB array)
- rate_limit (int: requests per minute)
- expires_at (timestamp)
- created_at, updated_at
- revoked_at (nullable)

# Agent permissions table
- agent_id
- resource_type (task, project, sprint)
- permission (read, write, execute)
- conditions (JSONB for fine-grained control)
```

### Implementation Strategy
1. Create `AgentTokenManager` GenServer
2. Implement token validation middleware
3. Add scopes/permissions system
4. Integrate with agent orchestration layer
5. Add admin UI for token management

---

## Phase 4: SAML & Enterprise SSO

### For Enterprise Deployments
- SAML 2.0 support
- LDAP directory integration
- JIT (Just-In-Time) provisioning
- Group/Team synchronization

### Planned Libraries
- `samly` for SAML handling
- Custom LDAP connector or `ldap_pooler`

---

## Security Considerations

### Current (MVP)
- [ ] HTTPS only in production
- [ ] Secure session cookies (HttpOnly, SameSite)
- [ ] Password requirements
- [ ] Rate limiting on login attempts

### Phase 2
- [ ] OAuth token encryption at rest
- [ ] Token refresh strategy
- [ ] Account linking verification
- [ ] OAuth CSRF protection

### Phase 3
- [ ] API key rotation ceremonies
- [ ] Audit logging for all agent actions
- [ ] Anomaly detection for agent behavior
- [ ] Delegation token expiration

### Phase 4
- [ ] SAML response validation
- [ ] Encryption key management
- [ ] Group membership caching
- [ ] Provision/deprovision workflows

---

## Migration Path

```
MVP Phase 1
├── Session-based auth
├── Local user management
└── Basic roles

Phase 2 (Month 2-3)
├── OAuth2 (GitHub, Google)
├── Multi-provider support
└── Enhanced user profiles

Phase 3 (Month 4-5)
├── Agent token service
├── API authentication
├── Scoped permissions
└── Delegation tokens

Phase 4 (Month 6+)
├── SAML/SSO
├── LDAP integration
├── Enterprise features
└── SSO with agent auth
```

---

## Related Issues & PRs
- [ ] TODO: Create when ready to implement

## Notes
- Consult security team before Phase 3/4 implementation
- Review OWASP guidelines for token management
- Plan backup authentication methods

