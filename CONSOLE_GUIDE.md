# Opening Phoenix Console (IEx)

## Interactive Elixir (IEx) Console Guide

IEx is the interactive Elixir shell where you can test code, query your database, and interact with your Phoenix app.

---

## 🐳 With Docker (Your Setup)

### Option 1: App is Already Running
If you have `docker-compose up` running in another terminal:

```bash
cd /Users/andrewriley/Phoenix/continuity
docker-compose exec web iex -S mix
```

Or use the shortcut:
```bash
make shell
```

### Option 2: Start Console Without Running App
Opens a console in a temporary container:

```bash
docker-compose run --rm web iex -S mix
```

### Option 3: Remote Console to Running App
Connect to an already-running Phoenix app:

```bash
docker-compose exec web iex -S mix phx.server
```

---

## 💻 Without Docker (Local Development)

If you want to run Phoenix locally without Docker:

### Start Console with Phoenix Server
```bash
cd /Users/andrewriley/Phoenix/continuity
iex -S mix phx.server
```

### Start Console Without Server
```bash
iex -S mix
```

---

## 📋 What You Can Do in the Console

### Test Your Database Connection
```elixir
# Check if Repo is working
Continuity.Repo.__info__(:functions)

# Run a simple query
Continuity.Repo.all(Continuity.SomeSchema)
```

### Reload Code
```elixir
# Recompile all modules
recompile()

# Or reload specific module
r Continuity.SomeModule
```

### Test Functions
```elixir
# Call any function from your app
Continuity.SomeContext.some_function()

# Create test data
%Continuity.User{name: "Test", email: "test@example.com"}
|> Continuity.Repo.insert()
```

### Get Help
```elixir
# Show help
h()

# Help for specific module
h Enum

# Help for specific function
h Enum.map
```

### Exit Console
```elixir
# Type one of these:
Ctrl + C (twice)
# or
Ctrl + D
# or
System.halt()
```

---

## 🎯 Common Use Cases

### 1. Query Database
```elixir
# Get all records
Continuity.Repo.all(Continuity.User)

# Get one record
Continuity.Repo.get(Continuity.User, 1)

# Run custom query
import Ecto.Query
query = from u in Continuity.User, where: u.email == "test@example.com"
Continuity.Repo.one(query)
```

### 2. Test Email/Mailer
```elixir
# Send test email
Continuity.Mailer.deliver(some_email)
```

### 3. Run Seeds
```elixir
# Run seed file
Code.eval_file("priv/repo/seeds.exs")
```

### 4. Check Ecto Migrations
```elixir
# Check migration status
Continuity.Repo.__adapter__().storage_status(Continuity.Repo.config())
```

### 5. Test LiveView Components
```elixir
# Test LiveView helpers
Phoenix.LiveView.Socket
```

---

## 🛠️ Useful IEx Commands

```elixir
# Clear screen
clear()

# Show history
h()

# Autocomplete (press Tab)
Enum.<TAB>

# Show process info
i self()

# List all processes
Process.list()

# Memory usage
:erlang.memory()

# Application info
Application.started_applications()
```

---

## 🔄 IEx with Phoenix Server Running

If you want both the console AND the Phoenix server running:

### Terminal 1: Start Phoenix
```bash
docker-compose up
```

### Terminal 2: Open Console
```bash
docker-compose exec web iex -S mix
```

Now you have:
- ✅ Phoenix server running on http://localhost:4000
- ✅ Interactive console to test code

---

## 🎨 Customize IEx

Create a `.iex.exs` file in your project root for custom startup:

```elixir
# .iex.exs
import Ecto.Query

# Aliases for quick access
alias Continuity.Repo

# Custom helper functions
defmodule IExHelpers do
  def reload! do
    Mix.Task.reenable("app.start")
    Application.stop(:continuity)
    Application.ensure_all_started(:continuity)
  end
end

IO.puts("IEx helpers loaded!")
IO.puts("Try: Repo, IExHelpers.reload!()")
```

---

## 🚨 Troubleshooting

### "Could not start application"
```bash
# Make sure dependencies are installed
docker-compose exec web mix deps.get

# Then try again
docker-compose exec web iex -S mix
```

### "Connection refused" to database
```bash
# Make sure database container is running
docker-compose ps

# Check database logs
docker-compose logs db
```

### Console hangs on startup
```bash
# Ctrl+C twice to exit
# Check if database migrations are needed
docker-compose exec web mix ecto.migrate
```

---

## 📚 Learn More

- [IEx Documentation](https://hexdocs.pm/iex/)
- [Ecto Query Guide](https://hexdocs.pm/ecto/Ecto.Query.html)
- [Phoenix Console Guide](https://hexdocs.pm/phoenix/phoenix_mix_tasks.html)

---

## ⚡ Quick Reference

```bash
# Open console (Docker, app running)
docker-compose exec web iex -S mix

# Open console (Docker, one-off)
docker-compose run --rm web iex -S mix

# Using Makefile
make shell

# Local (no Docker)
iex -S mix

# With Phoenix server
iex -S mix phx.server
```
