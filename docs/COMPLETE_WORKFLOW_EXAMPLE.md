# Complete Documentation Workflow Example

This shows a complete example of how to develop a feature with strict documentation requirements.

---

## Scenario: Building User Management Features

### Step 1: Plan the Feature

You're building user creation/authentication. You need:
- User schema
- Accounts context (business logic)
- Registration controller
- Tests

### Step 2: Create the Database Schema

**File: `priv/repo/migrations/20260706_create_users.exs`**

```elixir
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

✅ Migrations don't need @moduledoc (they're auto-generated)

### Step 3: Create the Schema (With Documentation!)

**File: `lib/continuity/accounts/user.ex`**

```elixir
defmodule Continuity.Accounts.User do
  @moduledoc """
  User schema for authentication and account management.

  ## Fields

  - `email` - User's email address (unique, required)
  - `password_hash` - Hashed password (required)
  - `name` - User's display name (optional)
  - `inserted_at` - Account creation time
  - `updated_at` - Last update time

  ## Relationships

  - `projects` - Has many projects owned by the user
  - `tasks` - Has many tasks assigned to the user
  - `comments` - Has many comments written by the user

  ## Validation

  See `changeset/2` for validation rules.

  ## Examples

      iex> User.changeset(%User{}, %{"email" => "alice@example.com", "password" => "secret123"})
      #Ecto.Changeset<...>
  """

  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :email, :string
    field :password_hash, :string
    field :password, :string, virtual: true
    field :name, :string

    has_many :projects, Continuity.Projects.Project, foreign_key: :owner_id
    has_many :tasks, Continuity.Tasks.Task, foreign_key: :assignee_id
    has_many :comments, Continuity.Comments.Comment

    timestamps(type: :utc_datetime)
  end

  @doc """
  Builds a changeset for creating or updating a user.

  Validates:
  - `email` is present and unique
  - `password` is at least 6 characters (on create)
  - `name` is optional

  ## Examples

      iex> changeset(%User{}, %{"email" => "alice@example.com", "password" => "secret123"})
      #Ecto.Changeset<valid: true, ...>

      iex> changeset(%User{}, %{"email" => "invalid"})
      #Ecto.Changeset<valid: false, ...>
  """
  @spec changeset(User.t(), map()) :: Ecto.Changeset.t()
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password, :name])
    |> validate_required([:email])
    |> validate_email()
    |> unique_constraint(:email)
    |> validate_password_on_create()
  end

  @doc """
  Builds a changeset for updating a user (without password).

  Used when user wants to update name or email only.

  ## Examples

      iex> changeset_update(%User{}, %{"name" => "Alice Smith"})
      #Ecto.Changeset<valid: true, ...>
  """
  @spec changeset_update(User.t(), map()) :: Ecto.Changeset.t()
  def changeset_update(user, attrs) do
    user
    |> cast(attrs, [:email, :name])
    |> validate_email()
    |> unique_constraint(:email)
  end

  # ===== Private Functions (Not in generated docs) =====

  # Validates email format
  defp validate_email(changeset) do
    changeset
    |> validate_format(:email, ~r/@/, message: "must contain @")
  end

  # Validates password and hashes it
  defp validate_password_on_create(changeset) do
    if changeset.action == :insert do
      changeset
      |> validate_required([:password])
      |> validate_length(:password, min: 6, max: 72)
      |> put_password_hash()
    else
      changeset
    end
  end

  # Hash password using bcrypt
  defp put_password_hash(changeset) do
    case changeset do
      %Ecto.Changeset{valid?: true, changes: %{password: password}} ->
        put_change(changeset, :password_hash, hash_password(password))

      changeset ->
        changeset
    end
  end

  # Helper: hash password
  defp hash_password(password) do
    # In real app, use bcrypt or argon2
    Base.encode64(:crypto.hash(:sha256, password))
  end
end
```

✅ **Module documented with `@moduledoc`**
✅ **All public functions have `@doc`**
✅ **All public functions have `@spec`**
✅ **Examples provided**
✅ **Error cases documented**

### Step 4: Create the Context Module (Business Logic)

**File: `lib/continuity/accounts/accounts.ex`**

```elixir
defmodule Continuity.Accounts do
  @moduledoc """
  Context for user account management.

  Handles:
  - User registration
  - User lookups
  - Password authentication
  - User updates

  All functions assume data is already validated at the controller level.
  Returns `{:ok, result}` or `{:error, reason}` tuples.

  ## Examples

      iex> Accounts.create_user(%{"email" => "alice@example.com", "password" => "secret123"})
      {:ok, %User{email: "alice@example.com"}}

      iex> Accounts.authenticate_user("alice@example.com", "secret123")
      {:ok, %User{email: "alice@example.com"}}
  """

  import Ecto.Query
  alias Continuity.Repo
  alias Continuity.Accounts.User

  @doc """
  Creates a new user account.

  Validates email uniqueness and password strength.
  Returns `{:ok, user}` on success or `{:error, changeset}` on validation failure.

  ## Examples

      iex> create_user(%{"email" => "alice@example.com", "password" => "secret123"})
      {:ok, %User{email: "alice@example.com", id: "user-123"}}

      iex> create_user(%{"email" => "invalid"})
      {:error, #Ecto.Changeset<...>}

      iex> create_user(%{"email" => "alice@example.com", "password" => "short"})
      {:error, #Ecto.Changeset<...>}
  """
  @spec create_user(map()) :: {:ok, User.t()} | {:error, Ecto.Changeset.t()}
  def create_user(attrs) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Gets a user by email.

  Returns `{:ok, user}` if found, `{:error, :not_found}` otherwise.

  ## Examples

      iex> get_user_by_email("alice@example.com")
      {:ok, %User{email: "alice@example.com"}}

      iex> get_user_by_email("nonexistent@example.com")
      {:error, :not_found}
  """
  @spec get_user_by_email(String.t()) :: {:ok, User.t()} | {:error, :not_found}
  def get_user_by_email(email) do
    case Repo.get_by(User, email: email) do
      nil -> {:error, :not_found}
      user -> {:ok, user}
    end
  end

  @doc """
  Authenticates a user with email and password.

  Compares provided password with stored hash.
  Returns `{:ok, user}` on success, `{:error, :invalid_credentials}` on failure.

  ## Examples

      iex> authenticate_user("alice@example.com", "secret123")
      {:ok, %User{email: "alice@example.com"}}

      iex> authenticate_user("alice@example.com", "wrongpassword")
      {:error, :invalid_credentials}
  """
  @spec authenticate_user(String.t(), String.t()) :: {:ok, User.t()} | {:error, :invalid_credentials}
  def authenticate_user(email, password) do
    case get_user_by_email(email) do
      {:ok, user} ->
        if verify_password(password, user.password_hash) do
          {:ok, user}
        else
          {:error, :invalid_credentials}
        end

      {:error, :not_found} ->
        {:error, :invalid_credentials}
    end
  end

  @doc """
  Updates a user's profile (name and email only).

  Password changes require separate endpoint.
  Returns `{:ok, user}` or `{:error, changeset}`.

  ## Examples

      iex> update_user(user, %{"name" => "Alice Smith"})
      {:ok, %User{name: "Alice Smith"}}
  """
  @spec update_user(User.t(), map()) :: {:ok, User.t()} | {:error, Ecto.Changeset.t()}
  def update_user(user, attrs) do
    user
    |> User.changeset_update(attrs)
    |> Repo.update()
  end

  # Private: verify password
  defp verify_password(password, hash) do
    # In real app, use bcrypt.checkpw or similar
    hash == Base.encode64(:crypto.hash(:sha256, password))
  end
end
```

✅ **Module has `@moduledoc`**
✅ **All public functions have `@doc` with examples**
✅ **All public functions have `@spec`**
✅ **Error cases documented**

### Step 5: Create the Controller (With Documentation)

**File: `lib/continuity_web/controllers/auth_controller.ex`**

```elixir
defmodule ContinuityWeb.AuthController do
  @moduledoc """
  Controller for user authentication (login/logout/signup).
  """

  use ContinuityWeb, :controller
  alias Continuity.Accounts

  @doc """
  Shows the login form.
  """
  def login(conn, _params) do
    render(conn, :login)
  end

  @doc """
  Handles login form submission.

  Authenticates user with email and password.
  Sets session on success or renders error.
  """
  def create_session(conn, %{"email" => email, "password" => password}) do
    case Accounts.authenticate_user(email, password) do
      {:ok, user} ->
        conn
        |> put_session(:user_id, user.id)
        |> put_flash(:info, "Logged in successfully!")
        |> redirect(to: ~p"/projects")

      {:error, :invalid_credentials} ->
        conn
        |> put_flash(:error, "Invalid email or password")
        |> render(:login)
    end
  end

  @doc """
  Shows the signup form.
  """
  def signup(conn, _params) do
    render(conn, :signup)
  end

  @doc """
  Handles signup form submission.

  Creates new user account and sets session on success.
  """
  def create_user(conn, %{"user" => user_params}) do
    case Accounts.create_user(user_params) do
      {:ok, user} ->
        conn
        |> put_session(:user_id, user.id)
        |> put_flash(:info, "Account created successfully!")
        |> redirect(to: ~p"/projects")

      {:error, changeset} ->
        render(conn, :signup, changeset: changeset)
    end
  end

  @doc """
  Handles logout.

  Clears session and redirects to login.
  """
  def logout(conn, _params) do
    conn
    |> clear_session()
    |> put_flash(:info, "Logged out successfully!")
    |> redirect(to: ~p"/login")
  end
end
```

✅ **Module has `@moduledoc`**
✅ **All public functions have `@doc`**

### Step 6: Write Tests (With Documentation)

**File: `test/continuity/accounts_test.exs`**

```elixir
defmodule Continuity.AccountsTest do
  use Continuity.DataCase

  alias Continuity.Accounts

  describe "create_user/1" do
    test "creates user with valid attributes" do
      assert {:ok, user} =
               Accounts.create_user(%{"email" => "alice@example.com", "password" => "secret123"})

      assert user.email == "alice@example.com"
    end

    test "returns error on invalid email" do
      assert {:error, changeset} = Accounts.create_user(%{"email" => "invalid", "password" => "secret123"})
      assert "must contain @" in errors_on(changeset).email
    end

    test "returns error on short password" do
      assert {:error, changeset} = Accounts.create_user(%{"email" => "alice@example.com", "password" => "short"})
      assert "at least 6 character" in errors_on(changeset).password
    end
  end

  describe "authenticate_user/2" do
    test "authenticates with correct password" do
      Accounts.create_user(%{"email" => "alice@example.com", "password" => "secret123"})

      assert {:ok, user} = Accounts.authenticate_user("alice@example.com", "secret123")
      assert user.email == "alice@example.com"
    end

    test "returns error on wrong password" do
      Accounts.create_user(%{"email" => "alice@example.com", "password" => "secret123"})

      assert {:error, :invalid_credentials} = Accounts.authenticate_user("alice@example.com", "wrongpass")
    end
  end
end
```

✅ **Tests document expected behavior**
✅ **Good test names act as documentation**

### Step 7: Check Everything

```bash
# Format code
mix format

# Compile and check for warnings
mix compile --warnings-as-errors

# Run tests
mix test

# Generate documentation
mix docs

# View documentation
open doc/index.html
```

All should pass! ✓

### Step 8: Commit

```bash
git add .
git commit -m "Add user authentication"

# Pre-commit hook runs:
# → Code formatting ✓
# → Compilation ✓
# → Tests ✓
# → Documentation generation ✓
# → No warnings ✓

# Commit succeeds! 🎉
```

---

## What You've Just Done

✅ Created a complete feature
✅ Documented every public module and function
✅ Wrote tests that pass
✅ Generated beautiful HTML documentation
✅ Learned Elixir patterns while documenting
✅ Made it easy for others (and future you!) to understand

---

## View Your Documentation

```bash
mix docs
open doc/index.html
```

You'll see:
- Module overview (from `@moduledoc`)
- All functions listed (from `@doc`)
- Examples showing how to use each function
- Type signatures (`@spec`)
- Function source code links

---

## Key Takeaways

1. **Write docs while coding** - not after
2. **Examples are powerful** - iex blocks show usage
3. **Type specs help** - show parameter and return types
4. **Error cases matter** - document them in @doc
5. **Tests + docs = clarity** - both help understanding

---

## For Rails Developers

This is **more** work than Rails, but here's why it's worth it:

| Rails | Elixir |
|-------|--------|
| Optional documentation | Enforced at commit |
| Separate from code | Inline with code |
| Easy to get out of sync | Can't get out of sync |
| Requires discipline | Automatic enforcement |

The upside: Your code is **self-documenting** and always accurate.

---

## Next Steps

1. **Apply this pattern** to every feature you build
2. **Reference DOCUMENTATION_STANDARDS.md** when confused
3. **Check generated docs** frequently
4. **Ask questions** if something is unclear

You're building great habits by doing this! 🚀

