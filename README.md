# Continuity

Continuity is a Phoenix/Elixir project planning app.

## Quick Start (Local Host Mode)

Use this mode when PostgreSQL is reachable on `localhost:5432`.

```bash
mix deps.get
POSTGRES_HOST=localhost mix ecto.create
POSTGRES_HOST=localhost mix ecto.migrate
POSTGRES_HOST=localhost PORT=4001 mix phx.server
```

Open: [`http://localhost:4001`](http://localhost:4001)

### Makefile shortcuts

```bash
make dev-host
make health-check
```

## Optional Docker Mode

If you are running inside Docker Compose, start services first and then run commands in the web container.
Service names can vary by compose file (for this project, `web` has been used in local testing).

```bash
docker compose up -d
docker compose ps
docker compose exec web mix phx.server
```

## Quality Checks

Run all local checks (format, compile, test, docs):

```bash
make health-check
```

Run the pre-commit pipeline:

```bash
mix precommit
```

Generate and view docs:

```bash
mix docs
open doc/index.html
```

## Troubleshooting

### Error: `tcp connect (db:5432): non-existing domain - :nxdomain`

You are likely running Phoenix on host while config expects Docker hostname `db`.
Run with:

```bash
POSTGRES_HOST=localhost PORT=4001 mix phx.server
```

### Error: `port 4000 already in use`

Find and stop the process using port 4000:

```bash
lsof -nP -iTCP:4000 -sTCP:LISTEN
kill <PID>
```

### Error: `(Mix) The task "docs" could not be found` when running `mix precommit`

Ensure `ex_doc` is available where `precommit` runs (commonly `:test` env in this project):
- `{:ex_doc, "~> 0.34", only: [:dev, :test], runtime: false}`

Then run:

```bash
mix deps.get
mix precommit
```

### Error: ExDoc logo copy failure

If `mix docs` reports a missing logo file, remove invalid `logo:` config from `docs()` in `mix.exs` or point it to an existing file.

## Planning Docs

- Feature plans index: `docs/plans/README.md`
- New epic guide: `docs/plans/_templates/HOW_TO_CREATE_AN_EPIC.md`
- Documentation rules: `docs/DOCUMENTATION_STANDARDS.md`
- Rails -> Phoenix guide: `docs/RAILS_TO_PHOENIX_GUIDE.md`

## Learn More

- Phoenix: https://www.phoenixframework.org/
- Phoenix Guides: https://hexdocs.pm/phoenix/overview.html
- Elixir: https://elixir-lang.org/
- Forum: https://elixirforum.com/
