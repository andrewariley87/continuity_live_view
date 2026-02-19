#!/bin/bash

echo "╔═══════════════════════════════════════════════════════╗"
echo "║   Docker Daemon Check & Troubleshooting               ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed!"
    echo ""
    echo "Install Docker Desktop for Mac:"
    echo "  https://www.docker.com/products/docker-desktop"
    exit 1
fi

echo "✅ Docker is installed"
echo ""

# Check if Docker daemon is running
if ! docker info &> /dev/null; then
    echo "❌ Docker daemon is NOT running"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "FIX: Start Docker Desktop"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Option 1: Using Spotlight"
    echo "  1. Press Cmd + Space"
    echo "  2. Type 'Docker'"
    echo "  3. Press Enter to open Docker Desktop"
    echo ""
    echo "Option 2: Using Applications"
    echo "  • Open Finder → Applications → Docker.app"
    echo ""
    echo "Option 3: From Terminal"
    echo "  • Run: open -a Docker"
    echo ""
    echo "Wait for Docker Desktop to start (you'll see the whale"
    echo "icon in your menu bar), then run this script again."
    echo ""

    # Try to open Docker Desktop automatically
    echo "Attempting to start Docker Desktop automatically..."
    if open -a Docker 2>/dev/null; then
        echo "✅ Docker Desktop launch initiated"
        echo ""
        echo "⏳ Waiting for Docker to start (this takes 10-30 seconds)..."
        echo ""

        # Wait for Docker to start (max 60 seconds)
        for i in {1..60}; do
            if docker info &> /dev/null; then
                echo "✅ Docker is now running!"
                echo ""
                docker --version
                docker-compose --version
                echo ""
                echo "You can now run: docker-compose up --build"
                exit 0
            fi
            echo -n "."
            sleep 1
        done

        echo ""
        echo "⚠️  Docker is taking longer than expected to start"
        echo "Please wait for the Docker whale icon to appear in your menu bar"
        echo "Then run this script again to verify"
    else
        echo "⚠️  Could not automatically start Docker Desktop"
        echo "Please start it manually using one of the options above"
    fi

    exit 1
else
    echo "✅ Docker daemon is running!"
    echo ""
    docker --version
    docker-compose --version
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "You're ready to start the app!"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Run this command:"
    echo "  cd /Users/andrewriley/Phoenix/continuity"
    echo "  docker-compose up --build"
    echo ""
fi
