.PHONY: help up down restart logs shell console iex test db-migrate db-reset db-create

help:
	@echo "Continuity - Available Commands:"
	@echo ""
	@echo "  make up          - Start all services"
	@echo "  make down        - Stop all services"
	@echo "  make restart     - Restart all services"
	@echo "  make logs        - View logs"
	@echo "  make shell       - Open IEx console (alias: console, iex)"
	@echo "  make test        - Run tests"
	@echo "  make db-create   - Create database"
	@echo "  make db-migrate  - Run migrations"
	@echo "  make db-reset    - Reset database"
	@echo ""

up:
	docker-compose up --build

down:
	docker-compose down

restart:
	docker-compose restart

logs:
	docker-compose logs -f

shell:
	docker-compose exec web iex -S mix

console: shell

iex: shell

test:
	docker-compose exec -e MIX_ENV=test web mix test

db-create:
	docker-compose exec web mix ecto.create

db-migrate:
	docker-compose exec web mix ecto.migrate

db-reset:
	docker-compose exec web mix ecto.reset
