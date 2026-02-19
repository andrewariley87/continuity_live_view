#!/bin/bash

echo "╔═══════════════════════════════════════════════════════╗"
echo "║   Phoenix Console (IEx) - Quick Launcher              ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo ""

cd /Users/andrewriley/Phoenix/continuity

# Check if docker-compose is running
if docker-compose ps | grep -q "continuity_web.*Up"; then
    echo "✅ App is running - Opening console..."
    echo ""
    docker-compose exec web iex -S mix
else
    echo "⚠️  App is not running"
    echo ""
    echo "Choose an option:"
    echo "  1) Start console in one-off container"
    echo "  2) Start app first (docker-compose up), then open console"
    echo "  3) Cancel"
    echo ""
    read -p "Enter choice (1-3): " choice

    case $choice in
        1)
            echo ""
            echo "Starting console..."
            docker-compose run --rm web iex -S mix
            ;;
        2)
            echo ""
            echo "Starting app in background..."
            docker-compose up -d
            echo ""
            echo "Waiting for app to be ready..."
            sleep 5
            echo ""
            echo "Opening console..."
            docker-compose exec web iex -S mix
            ;;
        3)
            echo "Cancelled"
            exit 0
            ;;
        *)
            echo "Invalid choice"
            exit 1
            ;;
    esac
fi
