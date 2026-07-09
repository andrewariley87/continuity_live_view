# Documentation Standards for Continuity

**Last Updated:** July 6, 2026  
**Status:** Strict Enforcement Required

---

## Overview

Documentation is **not optional** in Continuity. Every public function, module, and macro must have documentation. This ensures code quality, maintainability, and makes the codebase accessible to all team members (especially important as you're learning Elixir!).

All documentation is generated with **ExDoc** and viewable at `/doc/index.html` after running `mix docs`.

---

## Core Principle

> **"If it's public, it must be documented. If it's not documented, it's broken."**

---

## Required Documentation

### 1. Module Documentation (@moduledoc)

**Every module must have a @moduledoc** describing its purpose.

✅ **Good:**
```elixir
defmodule Continuity.Projects do
  @moduledoc """
  Context module for managing projects.

  Provides functions for creating, reading, updating, and deleting projects.
  Handles business logic around project lifecycle and permissions.

  ## Examples

      iex> {:ok, project} = Projects.create_project(user, %{"name" => "New Project"})
      iex> project.name
      "New Project"

      iex> Projects.list_projects(user)
      [%Project{}, ...]
  """

  # ... code ...
end
```

❌ **Bad:**
```elixir
defmodule Continuity.Projects do
  # No documentation!
  # ... code ...
end
```

### 2. Function Documentation (@doc)

**Every public function must have @doc** describing:
- What it does
- Parameters and their types
- Return value and its type
- Any important side effects
- Examples when helpful

✅ **Good:**
```elixir
@doc """
Creates a new project for the given user.

Returns `{:ok, project}` on success or `{:error, changeset}` on failure.

## Parameters

- `user` - The user creating the project (User struct)
- `attrs` - Map with `:name` and optional `:description` keys

## Examples

    iex> {:ok, project} = create_project(user, %{"name" => "Acme", "description" => "ACME Corp"})
    iex> project.name
    "Acme"

    iex> {:error, changeset} = create_project(user, %{"name" => ""})
    iex> changeset.valid?
    false
"""
def create_project(user, attrs) do
  %Project{}
  |> Project.changeset(attrs)
  |> Ecto.Changeset.put_change(:owner_id, user.id)
  |> Repo.insert()
end
```

❌ **Bad:**
```elixir
def create_project(user, attrs) do
  # No docs!
  # ...
end

# Or unclear docs
@doc "create a project"
def create_project(user, attrs) do
  # ...
end
```

### 3. Function Type Specifications (@spec)

**Public functions should have @spec** for better IDE support and type checking.

✅ **Good:**
```elixir
@spec create_project(User.t(), map()) :: {:ok, Project.t()} | {:error, Changeset.t()}
def create_project(user, attrs) do
  # ...
end

@spec list_projects(User.t()) :: [Project.t()]
def list_projects(user) do
  # ...
end
```

### 4. Schema Documentation

**Schemas must have @moduledoc** and document all important fields.

✅ **Good:**
```elixir
defmodule Continuity.Projects.Project do
  @moduledoc """
  Project schema.

  ## Fields

  - `name` - Project name (string, required)
  - `description` - Project description (string, optional)
  - `owner_id` - User ID of the project owner (UUID, required)
  - `status` - Project status: :active, :archived (atom, default: :active)
  - `inserted_at` - Project creation timestamp
  - `updated_at` - Last update timestamp

  ## Relationships

  - `owner` - Belongs to User
  - `tasks` - Has many Tasks
  - `sprints` - Has many Sprints
  """

  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "projects" do
    field :name, :string
    field :description, :string
    field :status, Ecto.Enum, values: [:active, :archived], default: :active
    belongs_to :owner, Continuity.Accounts.User
    has_many :tasks, Continuity.Tasks.Task, on_delete: :delete_all
    has_many :sprints, Continuity.Sprints.Sprint, on_delete: :delete_all

    timestamps(type: :utc_datetime)
  end

  # ... rest of schema ...
end
```

---

## Documentation Patterns

### Pattern 1: Context Module (Business Logic)

```elixir
defmodule Continuity.Projects do
  @moduledoc """
  Context for project management.

  Provides all project-related operations: creation, querying, updates, and deletion.
  Enforces business rules and permissions.
  """

  import Ecto.Query
  alias Continuity.Repo
  alias Continuity.Projects.Project
  alias Continuity.Accounts.User

  @doc """
  Lists all projects for a user.

  Returns a list of projects ordered by most recently updated first.

  ## Examples

      iex> list_projects(user)
      [%Project{name: "Acme"}, %Project{name: "Beta"}]
  """
  @spec list_projects(User.t()) :: [Project.t()]
  def list_projects(user) do
    Repo.all(from p in Project, where: p.owner_id == ^user.id, order_by: [desc: :updated_at])
  end

  @doc """
  Gets a single project by ID.

  Raises `Ecto.NoResultsError` if the project doesn't exist.

  ## Examples

      iex> get_project!(user, project_id)
      %Project{name: "Acme"}

      iex> get_project!(user, "invalid-id")
      ** (Ecto.NoResultsError)
  """
  @spec get_project!(User.t(), binary()) :: Project.t()
  def get_project!(user, project_id) do
    Repo.get_by!(Project, id: project_id, owner_id: user.id)
  end

  @doc """
  Creates a project with the given attributes.

  Returns `{:ok, project}` on success or `{:error, changeset}` on validation failure.

  ## Examples

      iex> create_project(user, %{"name" => "Acme", "description" => "ACME Corp"})
      {:ok, %Project{name: "Acme", description: "ACME Corp"}}

      iex> create_project(user, %{"name" => ""})
      {:error, #Ecto.Changeset<...>}
  """
  @spec create_project(User.t(), map()) :: {:ok, Project.t()} | {:error, Changeset.t()}
  def create_project(user, attrs) do
    %Project{}
    |> Project.changeset(attrs)
    |> Ecto.Changeset.put_change(:owner_id, user.id)
    |> Repo.insert()
  end

  # ... more functions ...
end
```

### Pattern 2: Changeset Documentation

```elixir
@doc """
Builds a changeset for creating or updating a project.

Validates that:
- name is present and unique per owner
- description is optional (max 1000 chars)
- status is one of the valid enum values

## Examples

    iex> changeset(%Project{}, %{"name" => "Acme"})
    #Ecto.Changeset<...>

    iex> changeset(%Project{}, %{})
    #Ecto.Changeset<valid: false, ...>
"""
@spec changeset(Project.t(), map()) :: Changeset.t()
def changeset(project, attrs) do
  project
  |> cast(attrs, [:name, :description, :status])
  |> validate_required([:name])
  |> validate_length(:description, max: 1000)
  |> unique_constraint(:name)
end
```

### Pattern 3: Private Function Documentation

Private functions (starting with `defp`) should also have `@doc` when they're non-trivial:

```elixir
@doc false
def private_helper_function(data) do
  # This prevents public documentation
  # but still shows in docstrings in IDE
end
```

Or for more complex private functions:

```elixir
# Internal: Validates project permissions
# This is documented but marked as private
defp validate_project_ownership(user, project) do
  if project.owner_id == user.id do
    :ok
  else
    {:error, :unauthorized}
  end
end
```

---

## Documentation Guidelines

### 1. Be Clear and Concise
```elixir
# ✅ Good - clear purpose
@doc """
Fetches a project by ID for the given user.
"""

# ❌ Bad - vague
@doc """
Gets the project.
"""
```

### 2. Include Examples
```elixir
# ✅ Good - shows usage
@doc """
Activates a project.

## Examples

    iex> activate_project(user, project)
    {:ok, %Project{status: :active}}
"""

# ❌ Bad - no examples
@doc "Activates a project"
```

### 3. Document Errors
```elixir
# ✅ Good - explains error cases
@doc """
Returns `{:ok, project}` on success.

Returns `{:error, :not_found}` if project doesn't exist.
Returns `{:error, :unauthorized}` if user doesn't own project.
"""

# ❌ Bad - doesn't mention errors
@doc "Updates a project"
```

### 4. Use Proper Markdown
```elixir
# ✅ Good - formatted with headers and lists
@doc """
Creates a project.

## Parameters
- `user` - Project owner
- `attrs` - Creation attributes

## Returns
{:ok, project} on success
{:error, changeset} on failure
"""

# ❌ Bad - plain text
@doc "Creates a project. Takes user and attrs. Returns ok or error."
```

### 5. Reference Related Functions
```elixir
# ✅ Good - helps navigation
@doc """
Updates a project.

See also:
- `create_project/2` for creation
- `get_project!/2` for fetching
- `delete_project/2` for deletion
"""

# ❌ Bad - isolated
@doc "Updates a project"
```

---

## For Rails Developers Learning Elixir

### Rails Patterns You Know

In Rails, documentation is often in comments or separate docs. In Elixir:

```ruby
# Rails style
class ProjectsController < ApplicationController
  # Updates a project
  def update
    @project.update(project_params)
  end
end
```

### Elixir Pattern (What We Use)

```elixir
# Elixir style - ExDoc generates HTML docs
defmodule ContinuityWeb.ProjectController do
  @doc """
  Updates a project with the given parameters.

  Returns the updated project or renders error page.
  """
  def update(conn, %{"project" => project_params}) do
    # ...
  end
end
```

**Key difference:** Elixir docs are machine-readable and generate interactive HTML documentation. This is a feature, not overhead!

---

## Enforcement Strategy

### 1. Compilation-Time Warnings

When you try to compile without docs, you'll see warnings:

```
warning: function create_project/2 is missing @doc documentation
  lib/continuity/projects/projects.ex:42

warning: module Continuity.Accounts is missing @moduledoc documentation
  lib/continuity/accounts.ex:1
```

### 2. Pre-commit Hook

The `mix precommit` task now includes `mix docs` which will fail if:
- Required docs are missing
- Documentation format is invalid
- Any compilation warnings exist

Run before pushing:
```bash
mix precommit
```

### 3. Code Review

**Every PR must include:**
- [ ] All public functions documented
- [ ] All modules documented
- [ ] Examples provided where helpful
- [ ] `mix docs` builds without warnings
- [ ] Documentation builds successfully

### 4. Definition of Done (Updated)

**A feature is only "done" when:**
- ✅ Code is written and tested
- ✅ **All public functions have @doc**
- ✅ **All modules have @moduledoc**
- ✅ **Examples provided in docs**
- ✅ `mix docs` builds without warnings
- ✅ Tests pass
- ✅ Code review approved

---

## Quick Commands

### Generate Documentation
```bash
# Generate HTML docs in doc/
mix docs

# View docs in browser
open doc/index.html

# On Linux
xdg-open doc/index.html
```

### Check for Missing Docs
```bash
# Compile and see all missing documentation warnings
mix compile
```

### Build with Pre-commit Checks (Includes Docs)
```bash
# This runs: compile, test, docs
mix precommit
```

---

## Documentation Template

Use this template for new modules:

```elixir
defmodule Continuity.Domain do
  @moduledoc """
  Context for [domain] management.

  Provides functions for:
  - [Operation 1]
  - [Operation 2]
  - [Operation 3]

  ## Examples

      iex> list_items(user)
      [%Item{}, ...]

      iex> create_item(user, %{"name" => "Item"})
      {:ok, %Item{}}
  """

  import Ecto.Query
  alias Continuity.Repo
  alias Continuity.Domain.Item

  @doc """
  Lists all items for a user.

  ## Examples

      iex> list_items(user)
      [%Item{name: "Item 1"}, %Item{name: "Item 2"}]
  """
  @spec list_items(User.t()) :: [Item.t()]
  def list_items(user) do
    # Implementation
  end

  @doc """
  Gets a single item by ID.

  Raises `Ecto.NoResultsError` if not found.

  ## Examples

      iex> get_item!(user, id)
      %Item{name: "Item 1"}
  """
  @spec get_item!(User.t(), binary()) :: Item.t()
  def get_item!(user, id) do
    # Implementation
  end

  @doc """
  Creates an item with the given attributes.

  ## Examples

      iex> create_item(user, %{"name" => "Item"})
      {:ok, %Item{name: "Item"}}

      iex> create_item(user, %{})
      {:error, changeset}
  """
  @spec create_item(User.t(), map()) :: {:ok, Item.t()} | {:error, Changeset.t()}
  def create_item(user, attrs) do
    # Implementation
  end
end
```

---

## Documentation Topics to Cover

For each feature you build, document:

### 1. **Happy Path**
```elixir
@doc """
## Examples

    iex> create_project(user, %{"name" => "My Project"})
    {:ok, %Project{name: "My Project"}}
"""
```

### 2. **Error Cases**
```elixir
@doc """
Returns `{:error, changeset}` if validation fails:
- name is empty
- name is not unique per user
- name exceeds 255 characters
"""
```

### 3. **Side Effects**
```elixir
@doc """
Creates a project and broadcasts update to all users.
Does not send email notifications (Phase 2 feature).
"""
```

### 4. **Permissions**
```elixir
@doc """
Only the project owner can update it.
Returns `{:error, :unauthorized}` if user doesn't own project.
"""
```

### 5. **Performance Considerations**
```elixir
@doc """
Use `preload(:tasks)` for large projects to avoid N+1 queries.

## Examples

    # Efficient - single query
    Repo.preload(:tasks) |> Repo.all()

    # Inefficient - N+1 queries
    Repo.all() |> Enum.map(fn p -> p.tasks end)
"""
```

---

## Common Mistakes to Avoid

### ❌ Mistake 1: Vague Documentation
```elixir
@doc "Does stuff"
def do_stuff(x, y) do
  # ...
end
```

### ✅ Fix: Be Specific
```elixir
@doc """
Combines user data with project information.

Takes a user and project ID, returns enriched project data
with user permissions included.
"""
def combine_data(user, project_id) do
  # ...
end
```

### ❌ Mistake 2: No Examples
```elixir
@doc "Gets the user by ID"
def get_user(id) do
  # ...
end
```

### ✅ Fix: Add Examples
```elixir
@doc """
Gets a user by their ID.

## Examples

    iex> get_user(1)
    {:ok, %User{name: "Alice"}}

    iex> get_user(999)
    {:error, :not_found}
"""
def get_user(id) do
  # ...
end
```

### ❌ Mistake 3: Ignoring Private Functions
```elixir
defp helper_function(data) do
  # No docs - but complex logic!
end
```

### ✅ Fix: Document Complex Private Functions
```elixir
@doc false  # Private but documented
def helper_function(data) do
  # Explain complex logic here
end
```

---

## Review Checklist for PRs

When reviewing code, check:

- [ ] Module has `@moduledoc`?
- [ ] All public functions have `@doc`?
- [ ] Examples provided for public functions?
- [ ] `@spec` defined for public functions?
- [ ] Error cases documented?
- [ ] `mix compile` runs without documentation warnings?
- [ ] `mix docs` builds successfully?

---

## Learning Resources

### ExDoc Documentation
- https://hexdocs.pm/ex_doc/

### Elixir Documentation Best Practices
- https://hexdocs.pm/elixir/writing-documentation.html

### Writing Good Examples
- https://hexdocs.pm/elixir/examples.html

---

## Summary

| Aspect | Requirement | Checked by |
|--------|-------------|-----------|
| Module docs | All modules must have `@moduledoc` | Compiler warnings |
| Function docs | All public functions must have `@doc` | Compiler warnings |
| Type specs | Public functions should have `@spec` | Code review |
| Examples | Important functions should have examples | Code review |
| Format | Must follow ExDoc markdown format | `mix docs` |
| Validation | `mix precommit` must pass (includes docs) | CI/CD |

---

## Quick Reference

### Add documentation to your feature:

1. **Every module:**
   ```elixir
   @moduledoc """
   What this module does
   """
   ```

2. **Every public function:**
   ```elixir
   @doc """
   What this function does.
   
   ## Examples
   
       iex> example_usage()
       expected_result
   """
   def function_name do
   end
   ```

3. **Public functions with complex inputs/outputs:**
   ```elixir
   @spec function_name(input_type) :: return_type
   def function_name(input) do
   end
   ```

4. **Before committing:**
   ```bash
   mix precommit  # Includes docs generation
   ```

---

**Remember:** Documentation written today saves debugging time tomorrow. Especially important as you're learning Elixir!

