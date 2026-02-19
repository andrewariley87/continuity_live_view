#!/bin/bash

echo "╔════════════════════════════════════════════════════════╗"
echo "║     Continuity - Phoenix App Test Runner               ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# Check if Docker is running
echo "🔍 Checking Docker daemon..."
if ! docker info &> /dev/null; then
    echo "❌ Docker daemon is not running"
    echo "⏳ Attempting to start Docker Desktop..."
    if open -a Docker 2>/dev/null; then
        echo "✅ Docker Desktop launch initiated"
        echo "⏳ Waiting 30 seconds for Docker to start..."
        sleep 30
    else
        echo "❌ Failed to start Docker Desktop"
        echo "Please start Docker Desktop manually and try again"
        exit 1
    fi
fi

echo "✅ Docker is running"
echo ""

# Check if containers are running
echo "🔍 Checking if services are running..."
if ! docker-compose ps | grep -q "web.*running"; then
    echo "📦 Services not running, starting them now..."
    docker-compose up -d

    echo "⏳ Waiting for services to be ready..."
    sleep 15

    # Wait for database to be ready
    echo "⏳ Waiting for database health check..."
    for i in {1..30}; do
        if docker-compose exec -T db pg_isready -U postgres &> /dev/null; then
            echo "✅ Database is ready"
            break
        fi
        if [ $i -eq 30 ]; then
            echo "❌ Database failed to become ready"
            exit 1
        fi
        sleep 1
    done
else
    echo "✅ Services are already running"
fi

echo ""
echo "🧪 Running tests..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Run the tests with MIX_ENV=test
docker-compose exec -e MIX_ENV=test web mix test

TEST_EXIT_CODE=$?

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ $TEST_EXIT_CODE -eq 0 ]; then
    echo "✅ Tests passed!"
else
    echo "❌ Tests failed with exit code $TEST_EXIT_CODE"
fi

exit $TEST_EXIT_CODE
