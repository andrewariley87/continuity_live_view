# Rails Developer's Guide to Phoenix/Elixir

**Note:** This guide is specifically for you, a Rails developer learning Phoenix and Elixir for Continuity!

---

## Quick Mental Model

### Rails Concepts → Phoenix Equivalents

| Rails | Phoenix | Difference |
|-------|---------|-----------|
| `app/models/` | `lib/continuity/` | Schemas in separate contexts |
| `ActiveRecord` | `Ecto` | Different paradigm (more functional) |
| `app/controllers/` | `lib/continuity_web/controllers/` | Similar, but more functional |
| `app/views/` | `lib/continuity_web/templates/` | Similar structure |
| `config/routes.rb` | `lib/continuity_web/router.ex` | Different syntax, similar concept |
| `db/migrate/` | `priv/repo/migrations/` | Very similar! |
| `bin/rails` | `mix` | Different CLI, similar purpose |
| `Gemfile` | `mix.exs` | Both dependency managers |
| `ERB templates` | `EEx templates` | Nearly identical! |
| Sessions/Cookies | Sessions/Cookies | Same (Phoenix uses plug) |

---

## Project Structure Comparison

### Rails App
```
myapp/
├── app/
│   ├── models/
│   ├── controllers/
│   ├── views/
│   └── helpers/
├── config/
├── db/
│   └── migrate/
└── Gemfile
```

### Phoenix App (Continuity)
```
continuity/
├── lib/
│   ├── continuity/           # Business logic (like models)
│   │   ├── accounts/
│   │   ├── projects/
│   │   └── tasks/
│   ├── continuity_web/       # Web layer (controllers, views)
│   │   ├── controllers/
│   │   ├── views/
│   │   ├── templates/
│   │   └── router.ex
│   └── continuity.ex
├── priv/
│   └── repo/
│       └── migrations/
└── mix.exs
```

**Key Difference:** Phoenix separates business logic (`lib/continuity/`) from web layer (`lib/continuity_web/`). Rails mixes them in `app/`.

---

## Side-by-Side Code Examples

### 1. Database Migrations

#### Rails
```ruby
# db/migrate/20260706_create_users.rb
class CreateUsers < ActiveRecord::Migration[7.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :name

      t.timestamps
    end
    
    add_index :users, :email, unique: true
  end
end
```

#### Phoenix/Elixir
```elixir
# priv/repo/migrations/20260706_create_users.exs
defmodule Continuity.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :email, :string, null: false
      add :password_hash, :string, null: false
      add :name, :string

      timestamps()
    end

    create unique_index(:users, [:email])
  end
end
```

**Similarities:**
- Same basic structure
- Timestamps added same way
- Indexes same concept

**Differences:**
- Phoenix uses `.exs` (Elixir scripts) instead of `.rb`
- `defmodule` instead of `class`
- No `change` vs `up/down` choice needed (automatic rollback)
- `add` syntax instead of `t.string`

---

### 2. Models/Schemas

#### Rails
```ruby
# app/models/user.rb
class User < ApplicationRecord
  has_many :tasks
  
  validates :email, presence: true, uniqueness: true
  validates :password, presence: true, length: { minimum: 6 }
  
  has_secure_password
  
  def full_name
    "#{first_name} #{last_name}"
  end
end
```

#### Phoenix/Elixir
```elixir
# lib/continuity/accounts/user.ex
defmodule Continuity.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :email, :string
    field :password_hash, :string
    field :password, :string, virtual: true  # Not stored in DB
    
    has_many :tasks, Continuity.Tasks.Task

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password])
    |> validate_required([:email, :password])
    |> unique_constraint(:email)
    |> validate_length(:password, min: 6)
  end

  def full_name(user) do
    "#{user.first_name} #{user.last_name}"
  end
end
```

**Similarities:**
- Schema validation
- Associations (`has_many`)
- Field definitions

**Major Differences:**
- **No class inheritance**: Use modules with `use Ecto.Schema`
- **Changesets instead of ActiveRecord directives**: Validation is explicit with `changeset/2`
- **Immutable data**: Functions take data and return new version
- **Explicit validation pipeline**: See exactly what's validated
- **Virtual fields**: Mark fields not stored in DB
- **Functions, not methods**: Use standalone functions, not class methods

**Key Mindset Shift:**
```ruby
# Rails: Validation happens on save
user.password = "short"
user.save  # Returns false, doesn't throw

# Elixir: Validation is explicit
changeset = User.changeset(%User{}, %{"password" => "short"})
changeset.valid?  # false
Repo.insert(changeset)  # {:error, changeset}
```

---

### 3. Controllers

#### Rails
```ruby
# app/controllers/projects_controller.rb
class ProjectsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project, only: [:show, :update, :delete]

  def index
    @projects = current_user.projects
    render :index
  end

  def show
    render :show
  end

  def create
    @project = current_user.projects.build(project_params)
    if @project.save
      redirect_to @project, notice: "Created"
    else
      render :new
    end
  end

  private

  def set_project
    @project = Project.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description)
  end
end
```

#### Phoenix/Elixir
```elixir
# lib/continuity_web/controllers/project_controller.ex
defmodule ContinuityWeb.ProjectController do
  use ContinuityWeb, :controller
  
  plug :require_login before: [action: :index]
  plug :set_project when action in [:show, :update, :delete]

  def index(conn, _params) do
    projects = Projects.list_projects(conn.assigns.current_user)
    render(conn, :index, projects: projects)
  end

  def show(conn, _params) do
    render(conn, :show, project: conn.assigns.project)
  end

  def create(conn, %{"project" => project_params}) do
    case Projects.create_project(conn.assigns.current_user, project_params) do
      {:ok, project} ->
        conn
        |> put_flash(:info, "Created")
        |> redirect(to: ~p"/projects/#{project}")
      
      {:error, changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  defp set_project(conn, _opts) do
    project = Projects.get_project!(conn.params["id"])
    assign(conn, :project, project)
  end

  defp require_login(conn, _opts) do
    if conn.assigns[:current_user] do
      conn
    else
      redirect(conn, to: ~p"/login")
    end
  end
end
```

**Similarities:**
- HTTP verbs (GET, POST, etc.)
- Before/plug filters
- Rendering templates
- Parameter passing

**Major Differences:**
- **No implicit rendering**: Must explicitly call `render(conn, ...)`
- **Pattern matching on params**: `%{"project" => project_params}`
- **Explicit error handling**: `:ok` and `:error` tuples instead of exceptions
- **Plugs instead of filters**: More composable, explicit pipeline
- **No implicit current_user**: Must pass through `conn.assigns`
- **Conn threading**: Every action takes `conn` and returns `conn`
- **Helper functions not methods**: Use standalone functions from context modules

**Key Mindset Shift:**
```ruby
# Rails: Implicit magic
before_action :authenticate_user!
@projects = current_user.projects  # Magic methods

# Elixir: Explicit everything
plug :require_login
projects = Projects.list_projects(conn.assigns.current_user)
```

---

### 4. Views/Templates

#### Rails
```erb
<!-- app/views/projects/index.html.erb -->
<h1>My Projects</h1>
<table>
  <% @projects.each do |project| %>
    <tr>
      <td><%= project.name %></td>
      <td><%= link_to "View", project_path(project) %></td>
    </tr>
  <% end %>
</table>
<%= link_to "New Project", new_project_path, class: "btn" %>
```

#### Phoenix/Elixir
```eex
<!-- lib/continuity_web/templates/project/index.html.heex -->
<h1>My Projects</h1>
<table>
  <%= for project <- @projects do %>
    <tr>
      <td><%= project.name %></td>
      <td><%= link("View", to: ~p"/projects/#{project}") %></td>
    </tr>
  <% end %>
</table>
<%= link("New Project", to: ~p"/projects/new", class: "btn") %>
```

**Similarities:**
- ERB/EEx are almost identical!
- Loop syntax `for` (Rails) vs `<%= for ... do %>`
- Link helpers similar concept

**Differences:**
- `.heex` (HTML + EEx) vs `.erb`
- `~p` sigil for path generation (type-safe!)
- `for` is Elixir expression, not ERB syntax
- Function-style `link()` instead of Rails helper

---

### 5. Routing

#### Rails
```ruby
# config/routes.rb
Rails.application.routes.draw do
  resources :projects
  resources :tasks
  
  get '/login', to: 'sessions#new'
  post '/login', to: 'sessions#create'
  delete '/logout', to: 'sessions#destroy'
end
```

#### Phoenix/Elixir
```elixir
# lib/continuity_web/router.ex
defmodule ContinuityWeb.Router do
  use ContinuityWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :protect_from_forgery
    plug :put_user_token
  end

  scope "/", ContinuityWeb do
    pipe_through :browser

    resources :projects
    resources :tasks
    
    get "/login", SessionController, :new
    post "/login", SessionController, :create
    delete "/logout", SessionController, :destroy
  end
end
```

**Similarities:**
- Resource routing
- Named routes
- RESTful conventions

**Differences:**
- Pipelines (plugs) are explicit at top
- Explicit scope and module naming
- Routes are function calls, not DSL strings
- Pipelines handle things like CSRF, sessions

---

## Key Mental Shifts for Rails Developers

### 1. Immutability

**Rails (Mutable):**
```ruby
user = User.find(1)
user.name = "Alice"
user.save  # Modifies in place

# Or
User.update(1, name: "Alice")  # Modifies DB
```

**Elixir (Immutable):**
```elixir
user = User.get!(1)
{:ok, updated_user} = Users.update_user(user, %{"name" => "Alice"})
# Original 'user' is unchanged
# 'updated_user' is a new map

# Or pipe-based
user
|> User.changeset(%{"name" => "Alice"})
|> Repo.update()
```

**Implication:** You can't accidentally modify shared state. Data flows through functions explicitly.

---

### 2. Error Handling

**Rails (Exceptions):**
```ruby
begin
  user = User.find(id)  # Raises if not found
  user.update!(name: "Alice")  # Raises if invalid
rescue => e
  render_error(e)
end
```

**Elixir (Tuples):**
```elixir
case Users.get_user(id) do
  {:ok, user} ->
    case Users.update_user(user, params) do
      {:ok, updated_user} -> render_success(updated_user)
      {:error, changeset} -> render_error(changeset)
    end
  
  {:error, :not_found} ->
    render_not_found()
end

# Or with pipe + with
with {:ok, user} <- Users.get_user(id),
     {:ok, updated_user} <- Users.update_user(user, params) do
  render_success(updated_user)
else
  {:error, reason} -> render_error(reason)
end
```

**Implication:** Errors are data, not exceptions. You handle them explicitly.

---

### 3. Validation

**Rails (Implicit on the model):**
```ruby
class User < ApplicationRecord
  validates :email, presence: true, uniqueness: true
end

user = User.new(email: nil)
user.valid?  # false (doesn't hit DB)
user.save    # false, no DB hit
user.errors  # #<ActiveModel::Errors ...>
```

**Elixir (Explicit changesets):**
```elixir
changeset = User.changeset(%User{}, %{"email" => nil})
changeset.valid?  # false

case Repo.insert(changeset) do
  {:ok, user} -> ...
  {:error, changeset} -> 
    # changeset.errors has validation info
    {:error, changeset}
end
```

**Implication:** Validation is a separate, explicit step. You build a changeset, validate it, then persist.

---

### 4. Concurrency Model

**Rails (Thread-based):**
```ruby
# Each request runs in a thread
# Connection pooling manages DB connections
# Gems like Sidekiq use background workers

rails s  # Starts Puma with thread pool
```

**Elixir (Process-based):**
```elixir
# Each request runs in a lightweight process
# Millions of processes possible
# Supervision trees handle failures automatically
# GenServer patterns for stateful processes

mix phx.server  # Starts Phoenix with process pool
```

**Implication:** Elixir's processes are much lighter than Ruby threads. You can have millions. Supervision trees restart failed processes automatically.

---

### 5. Context Modules (No Rails Equivalent!)

Phoenix recommends organizing business logic into "contexts" - modules that group related functions.

**Continuity Example:**
```elixir
# lib/continuity/projects/projects.ex
defmodule Continuity.Projects do
  import Ecto.Query
  alias Continuity.Repo
  alias Continuity.Projects.Project

  def list_projects(user) do
    Repo.all(from p in Project, where: p.owner_id == ^user.id)
  end

  def get_project!(id) do
    Repo.get!(Project, id)
  end

  def create_project(user, attrs) do
    %Project{}
    |> Project.changeset(attrs)
    |> Ecto.Changeset.put_change(:owner_id, user.id)
    |> Repo.insert()
  end

  def update_project(project, attrs) do
    project
    |> Project.changeset(attrs)
    |> Repo.insert()
  end
end
```

**Benefits:**
- Cleaner than putting everything on models
- Grouped related database operations
- Easy to test
- Single place to change business rules

**Rails equivalent:** Service objects or concern modules, but less idiomatic.

---

## Common Rails Patterns & Phoenix Equivalents

### Database Queries

#### Rails (ActiveRecord)
```ruby
# Querying
User.where(active: true).order(:name)
User.joins(:projects).group('users.id').having('count(projects.id) > 0')
User.pluck(:email)

# Updates
User.update_all(status: 'active')
user.update(name: 'Alice', email: 'alice@example.com')
```

#### Phoenix/Elixir (Ecto)
```elixir
# Querying
from(u in User, where: u.active == true, order_by: u.name) |> Repo.all()
from(u in User, join: p in assoc(u, :projects), group_by: u.id, having: count(p.id) > 0) |> Repo.all()
from(u in User, select: u.email) |> Repo.all()

# Updates
Ecto.Query.update(from(u in User), set: [status: "active"]) |> Repo.update_all()
user |> User.changeset(%{name: "Alice", email: "alice@example.com"}) |> Repo.update()
```

**Key Difference:** Ecto queries are composable pipelines. You build queries explicitly.

---

### Authentication

#### Rails (Devise)
```ruby
# Gemfile
gem 'devise'

# Model
class User < ApplicationRecord
  devise :database_authenticatable, :registerable
end

# Controller
before_action :authenticate_user!
current_user  # Magic method
```

#### Phoenix/Elixir (Manual or pow)
```elixir
# mix.exs
{:pow, "~> 1.0.30"}

# User Schema
defmodule Continuity.Accounts.User do
  use Pow.Ecto.Schema
  # ... rest of schema
end

# Controller
plug :require_login before: [action: :create]

defp require_login(conn, _opts) do
  if Map.has_key?(conn.assigns, :current_user) do
    conn
  else
    redirect(conn, to: ~p"/login")
  end
end
```

**Better approach:** Use `phoenix_live_view` with authentication plug.

---

### Background Jobs

#### Rails (Sidekiq)
```ruby
# Gemfile
gem 'sidekiq'

# Job
class SendEmailJob < ApplicationJob
  queue_as :default
  
  def perform(user_id)
    user = User.find(user_id)
    UserMailer.welcome(user).deliver_later
  end
end

# Usage
SendEmailJob.perform_later(user.id)
```

#### Phoenix/Elixir (Oban)
```elixir
# mix.exs
{:oban, "~> 2.14"}

# Worker
defmodule Continuity.Workers.SendEmailWorker do
  use Oban.Worker, queue: :default

  def perform(%Oban.Job{args: %{"user_id" => user_id}}) do
    user = Accounts.get_user!(user_id)
    UserEmail.welcome(user) |> Mailer.deliver_later()
  end
end

# Usage
%{"user_id" => user.id} |> Continuity.Workers.SendEmailWorker.new() |> Oban.insert()
```

**Benefit:** Oban is PostgreSQL-backed, no Redis needed!

---

### Sessions & Cookies

#### Rails
```ruby
# Setting
session[:user_id] = user.id

# Getting
current_user_id = session[:user_id]

# Plug (in Rails, implicit)
User.find(session[:user_id])
```

#### Phoenix/Elixir
```elixir
# Setting
conn |> put_session(:user_id, user.id)

# Getting
user_id = get_session(conn, :user_id)

# Plug (explicit)
def load_user(conn, _opts) do
  case get_session(conn, :user_id) do
    user_id when is_integer(user_id) ->
      user = Accounts.get_user!(user_id)
      assign(conn, :current_user, user)
    
    _ -> assign(conn, :current_user, nil)
  end
end
```

**Benefit:** Explicit and composable with plug pipeline.

---

## Elixir/Phoenix Concepts Without Rails Equivalents

### 1. Pattern Matching
```elixir
# Most powerful Elixir feature
{:ok, user} = Accounts.get_user(1)  # Destructure success
{:error, reason} = Accounts.get_user(999)  # Match errors

# Or with case
case Accounts.get_user(id) do
  {:ok, user} -> "Found: #{user.name}"
  {:error, :not_found} -> "User not found"
end

# In function parameters
def handle_response({:ok, data}), do: data
def handle_response({:error, reason}), do: {:error, reason}
```

**Rails doesn't have this!** It's one of Elixir's superpowers.

---

### 2. Pipe Operator
```elixir
# You've probably seen |>
user
|> User.changeset(%{name: "Alice"})
|> Repo.update()
|> case do
  {:ok, user} -> user
  {:error, changeset} -> changeset
end

# Equivalent without pipe:
case Repo.update(User.changeset(user, %{name: "Alice"})) do
  {:ok, user} -> user
  {:error, changeset} -> changeset
end

# Much more readable!
```

**Rails doesn't have this** (some gems add it). Elixir has it built-in.

---

### 3. Supervision Trees & Processes

**Rails:** Doesn't have built-in process supervision.

**Elixir:**
```elixir
# lib/continuity/application.ex
defmodule Continuity.Application do
  use Application

  def start(_type, _args) do
    children = [
      Continuity.Repo,
      {Phoenix.PubSub, name: Continuity.PubSub},
      ContinuityWeb.Endpoint,
      {Oban, oban_config()}
    ]

    opts = [strategy: :one_for_one, name: Continuity.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
```

**Benefit:** If Oban crashes, it restarts automatically. If Endpoint crashes, everything restarts. Fault tolerance built-in!

---

### 4. LiveView (Real-Time Web without JavaScript)

**Rails:** No equivalent! Requires hotwire/turbo for real-time.

**Phoenix:**
```elixir
# lib/continuity_web/live/task_live.ex
defmodule ContinuityWeb.TaskLive do
  use ContinuityWeb, :live_view

  def mount(_params, _session, socket) do
    Phoenix.PubSub.subscribe(Continuity.PubSub, "tasks")
    {:ok, socket}
  end

  def handle_event("update_status", %{"status" => status, "id" => id}, socket) do
    Tasks.update_task(id, %{status: status})
    # Broadcast to all users
    Phoenix.PubSub.broadcast(Continuity.PubSub, "tasks", {:task_updated, id})
    {:noreply, socket}
  end

  def handle_info({:task_updated, id}, socket) do
    task = Tasks.get_task!(id)
    # UI updates in real-time, no page refresh
    {:noreply, assign(socket, :task, task)}
  end
end
```

**Benefit:** Real-time updates without JavaScript!

---

### 5. Protocols (Polymorphism)

**Rails:** Use inheritance or modules.

**Elixir:**
```elixir
# Define a protocol
defprotocol Convertible do
  def to_json(data)
end

# Implement for different types
defimpl Convertible, for: User do
  def to_json(user) do
    %{"name" => user.name, "email" => user.email}
  end
end

defimpl Convertible, for: Project do
  def to_json(project) do
    %{"name" => project.name, "owner" => project.owner_id}
  end
end

# Use it
Convertible.to_json(user)  # Calls correct implementation
```

**Rails equivalent:** Single dispatch methods or modules, less elegant.

---

## Learning Path for Rails Developers

### Week 1: Syntax & Core Concepts
- [ ] Learn Elixir syntax (atoms, tuples, pattern matching)
- [ ] Understand immutability vs Rails mutability
- [ ] Get comfortable with pipe operator
- [ ] Learn `case`, `with`, function guards

**Resources:**
- Elixir School: https://elixirschool.com/
- Elixir Guide Docs: https://elixir-lang.org/getting-started/introduction.html

### Week 2: Phoenix Basics
- [ ] Build a basic Phoenix app without Continuity
- [ ] Learn routing, controllers, views
- [ ] Understand Ecto migrations and schemas
- [ ] Build a simple CRUD app

**Resources:**
- Phoenix Getting Started: https://hexdocs.pm/phoenix/overview.html
- Ecto Guide: https://hexdocs.pm/ecto/getting-started.html

### Week 3-4: Start Continuity MVP
- [ ] Create database migrations (Week 1 of checklist)
- [ ] Build User model/schema
- [ ] Implement authentication
- [ ] Build Project CRUD
- [ ] Build Task CRUD

### Week 5+: Advanced Features
- [ ] Learn GenServer (Elixir processes)
- [ ] Understand LiveView
- [ ] Learn about supervision trees
- [ ] Build agent communication

---

## Common Gotchas for Rails Developers

### 1. No String Interpolation in Patterns
```elixir
# ❌ Wrong - strings don't pattern match like in Rails
case user do
  "admin" -> "admin user"
  _ -> "other"
end

# ✅ Right - use atoms for pattern matching
case user.role do
  :admin -> "admin user"
  _ -> "other user"
end
```

### 2. Ecto Doesn't Load Associations by Default
```elixir
# ❌ Wrong - won't have tasks loaded
user = Repo.get!(User, 1)
user.tasks  # Raises: association :tasks not loaded

# ✅ Right - preload explicitly
user = Repo.get!(User, 1) |> Repo.preload(:tasks)
user.tasks  # Works!

# Or in query
from(u in User, preload: [:tasks])
```

### 3. Changesets vs ActiveRecord Save
```elixir
# ❌ Wrong - trying to use changeset like ActiveRecord
user = User.new(name: "Alice")  # Not how Ecto works!

# ✅ Right - build changeset, then persist
changeset = User.changeset(%User{}, %{name: "Alice"})
Repo.insert(changeset)
```

### 4. List vs Map Distinction
```elixir
# Rails treats both similarly
hash = {a: 1, b: 2}
hash[:a]  # 1

# Elixir distinguishes
map = %{a: 1, b: 2}
map[:a]  # 1

list = [1, 2, 3]
list[0]  # ❌ Error! Use Enum.at(list, 0) or pattern matching

# ✅ Pattern matching on lists
[head | tail] = [1, 2, 3]
head  # 1
tail  # [2, 3]
```

### 5. Anonymous Functions Need Capture (&)
```elixir
# ❌ Wrong
Enum.map([1, 2, 3], to_string)  # Error!

# ✅ Right - use capture operator
Enum.map([1, 2, 3], &to_string/1)
Enum.map([1, 2, 3], &String.upcase/1)

# Or anonymous function
Enum.map([1, 2, 3], fn x -> to_string(x) end)
```

---

## Command Cheat Sheet

### Rails → Mix (Elixir)

| Task | Rails | Elixir/Phoenix |
|------|-------|----------------|
| Start server | `rails s` | `mix phx.server` |
| Console | `rails c` | `iex -S mix phx.server` |
| Migrations | `rails db:migrate` | `mix ecto.migrate` |
| New migration | `rails generate migration` | `mix ecto.gen.migration` |
| Run tests | `rails test` | `mix test` |
| Create database | `rails db:create` | `mix ecto.create` |
| Drop database | `rails db:drop` | `mix ecto.drop` |
| Generate code | `rails generate` | `mix phx.gen.schema` |
| Install deps | `bundle install` | `mix deps.get` |

---

## FAQ for Rails Developers

### Q: Where is `app/models` equivalent in Phoenix?

**A:** Models are split into contexts. Your business logic lives in `lib/continuity/projects/`, `lib/continuity/tasks/`, etc. The schema definitions live there too.

```
lib/continuity/
├── projects/
│   ├── project.ex         # Schema
│   └── projects.ex        # Context (like a service)
├── tasks/
│   ├── task.ex           # Schema
│   └── tasks.ex          # Context
└── accounts/
    ├── user.ex           # Schema
    └── accounts.ex       # Context
```

### Q: Why are controllers taking `conn` as first argument?

**A:** The `conn` (connection) is like Rails's `self`. It holds all request/response data. By passing it explicitly, you can see data flow clearly. Much more functional!

### Q: Do I need to use LiveView?

**A:** For Continuity MVP: Not for everything, but you should use it for:
- Real-time task board updates (Phase 2)
- Live form validation
- Interactive UI components

You can still use traditional controllers for API endpoints.

### Q: How do I debug in Phoenix?

**A:** Use `IO.inspect()` (like `puts` in Rails):

```elixir
user = Repo.get!(User, 1)
|> IO.inspect(label: "Loaded user")
|> User.changeset(%{name: "Alice"})
|> IO.inspect(label: "Changeset")
```

Or use `iex` debugger:
```elixir
require IEx
IEx.pry()  # Breakpoint
```

### Q: What about N+1 query problems?

**A:** Same solution: preload associations!

```elixir
# ❌ N+1 problem
users = Repo.all(User)
for user <- users, do: user.projects  # N queries!

# ✅ Preload
users = Repo.all(User) |> Repo.preload(:projects)
for user <- users, do: user.projects  # 1 query!
```

### Q: How do I handle exceptions in Phoenix?

**A:** Phoenix uses tuples, not exceptions. Catch errors explicitly:

```elixir
case Repo.get(User, id) do
  nil -> {:error, :not_found}
  user -> {:ok, user}
end

# Or use get! for "must exist" scenarios
user = Repo.get!(User, id)  # Raises if not found
```

---

## Resources for Learning

### Official Docs
- **Elixir:** https://elixir-lang.org/getting-started/
- **Phoenix:** https://hexdocs.pm/phoenix/
- **Ecto:** https://hexdocs.pm/ecto/

### For Rails Developers Specifically
- **"Programming Elixir"** by Dave Thomas (best book)
- **"Programming Phoenix"** by Bruce Tate & Chris McCord
- **Elixir School** (https://elixirschool.com/) - Great structured learning
- **"Learn Elixir"** video series by Pragmatic Studios

### Community
- **Elixir Forum:** https://elixirforum.com/
- **Elixir Slack:** https://slack.elixir-lang.org/
- **Phoenix Discord:** https://discord.gg/phoenix-framework

---

## Your Continuity Learning Path

**Week 1-2:** Foundation
- Use this guide to understand conceptual mappings
- Build database migrations (familiar from Rails!)
- Learn Ecto schemas (similar to Rails models)

**Week 3-5:** Controllers & Views
- Build CRUD controllers (familiar pattern!)
- Learn LiveView (new concept, very cool)
- Build task board (interactive!)

**Week 6-7:** Agents & GenServer
- This is where Elixir shines
- GenServer concepts don't exist in Rails
- Async communication between processes

**Week 8-10:** Polish & Testing
- ExUnit is similar to Rails testing
- Write tests for contexts (like service specs)
- Deploy with Docker (familiar!)

---

## Final Thoughts

You're coming from Rails, which is great! You already know:
- Web application architecture
- Database design
- Testing practices
- Deployment strategies

What's new in Elixir/Phoenix:
- **Immutable data** (game-changer once you get it)
- **Pattern matching** (most powerful feature)
- **Explicit everything** (less magic than Rails)
- **Processes & concurrency** (built-in to language)
- **Fault tolerance** (supervision trees)

The hardest part for Rails devs is letting go of "magic" and embracing explicitness. But once you do, you'll write clearer, more maintainable code.

**You've got this!** 💪

---

**Created:** July 6, 2026  
**For:** Rails developers learning Phoenix/Elixir  
**Keep handy during:** Weeks 1-4 of Continuity development

