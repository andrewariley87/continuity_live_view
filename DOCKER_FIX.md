# Docker Daemon Not Running - Fix Guide

## Problem
```
Cannot connect to the Docker daemon at unix:///Users/andrewriley/.docker/run/docker.sock
Is the docker daemon running?
```

## Solution: Start Docker Desktop

### Quick Fix (Recommended)

Run this automated script:
```bash
cd /Users/andrewriley/Phoenix/continuity
chmod +x check_docker.sh
./check_docker.sh
```

This will:
- Check if Docker is installed
- Attempt to start Docker Desktop automatically
- Wait for it to be ready
- Verify everything is working

---

### Manual Fix

#### Option 1: Spotlight Search (⌘ + Space)
1. Press `Cmd + Space`
2. Type **"Docker"**
3. Press **Enter**

#### Option 2: Applications Folder
1. Open **Finder**
2. Go to **Applications**
3. Double-click **Docker.app**

#### Option 3: Terminal Command
```bash
open -a Docker
```

---

## How to Know Docker is Ready

Look for these signs:
1. **Menu Bar**: Docker whale icon appears in top-right menu bar
2. **Icon Status**: Whale icon is steady (not animated)
3. **Test Command**: Run `docker info` without errors

---

## After Docker Starts

Wait 10-30 seconds for Docker to fully initialize, then run:

```bash
cd /Users/andrewriley/Phoenix/continuity
docker-compose up --build
```

---

## Verify Docker is Working

```bash
# Check Docker is running
docker info

# Check versions
docker --version
docker-compose --version

# Test with hello-world
docker run hello-world
```

---

## Troubleshooting

### Docker Desktop Won't Start

1. **Restart Docker Desktop**:
   - Click Docker icon in menu bar → Quit Docker Desktop
   - Wait 5 seconds
   - Open Docker Desktop again

2. **Restart Your Mac**:
   - Sometimes a restart is needed after Docker installation

3. **Check System Requirements**:
   - macOS 11 or newer
   - At least 4GB RAM available

4. **Reinstall Docker Desktop** (if needed):
   - Download from: https://www.docker.com/products/docker-desktop
   - Drag to Applications folder
   - Open Docker.app

---

## Common Issues

### "Docker.app" can't be opened
- Go to System Preferences → Security & Privacy
- Click "Open Anyway" for Docker

### No Docker Icon in Menu Bar
- Check Activity Monitor for "Docker" process
- If not running, open Docker from Applications

### Permission Denied
```bash
sudo chmod 666 /var/run/docker.sock
```

---

## Next Steps

Once Docker is running:

```bash
# Start your Phoenix app
cd /Users/andrewriley/Phoenix/continuity
docker-compose up --build

# Visit in browser
# http://localhost:4000
```

---

## Auto-Start Docker (Optional)

To make Docker start automatically on login:

1. Open **Docker Desktop**
2. Click Docker icon in menu bar
3. Click **Preferences/Settings**
4. Check **"Start Docker Desktop when you log in"**
