# Continuity - Docker Quick Start

## 🎉 Docker Configuration Added!

All Docker files have been created and database config has been updated.

## 🚀 Start the Application

Run this command from the `continuity` directory:

```bash
cd /Users/andrewriley/Phoenix/continuity
docker-compose up --build
```

This will:
1. ✅ Build the Docker containers
2. ✅ Start PostgreSQL database
3. ✅ Create the database automatically
4. ✅ Start the Phoenix server

## 🌐 Access the App

Once you see "Access ContinuityWeb.Endpoint at http://localhost:4000", open:

**http://localhost:4000**

## 📋 Useful Commands

```bash
# View logs
docker-compose logs -f

# Stop the app
docker-compose down

# Restart
docker-compose restart

# Run migrations (when you create them)
docker-compose exec web mix ecto.migrate

# Open IEx shell
docker-compose exec web iex -S mix

# Run tests
docker-compose exec web mix test

# Access PostgreSQL
docker-compose exec db psql -U postgres -d continuity_dev
```

## 📁 Files Created

- ✅ `Dockerfile` - Production build
- ✅ `Dockerfile.dev` - Development container
- ✅ `docker-compose.yml` - Service orchestration
- ✅ `.dockerignore` - Build exclusions
- ✅ `.env` - Environment variables
- ✅ `.env.example` - Environment template
- ✅ `Makefile` - Shortcut commands

## ⚙️ Configuration Updated

- ✅ `config/dev.exs` - Database now uses Docker service "db"
- ✅ HTTP binding changed to `{0, 0, 0, 0}` for Docker access
- ✅ Environment variables for database credentials
- ✅ `.gitignore` updated to exclude `.env`

## 🎯 What Happens on Startup

The `docker-compose.yml` is configured to:
1. Start PostgreSQL container first
2. Wait for database to be healthy
3. Install dependencies (`mix deps.get`)
4. Create database (`mix ecto.create`)
5. Start Phoenix server (`mix phx.server`)

## 🔄 Next Steps

After the app starts:
1. Visit http://localhost:4000
2. You should see the Phoenix welcome page
3. Start building your app!

## 🛑 To Stop

Press `Ctrl+C` or run:

```bash
docker-compose down
```

---

**Ready? Start the app now:**

```bash
cd /Users/andrewriley/Phoenix/continuity
docker-compose up --build
```
