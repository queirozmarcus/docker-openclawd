# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Docker wrapper for [OpenClaw](https://openclaw.ai/) bot framework. OpenClaw is installed at image build time via official install script (`https://openclaw.ai/install.sh`). Base image is `node:22-slim`. This is a thin wrapper that handles setup automation and token management.

## Quick Start

```bash
# First time setup
./setup.sh                      # Build + interactive onboarding (generates ~/.openclaw/openclaw.json inside container)
docker compose up -d            # Start gateway daemon
./post-setup.sh                 # Extract token to .env, print dashboard URL

# Every other time
docker compose up -d            # Starts with auto-restart policy
```

## Common Commands

| Command | Purpose |
|---------|---------|
| `docker compose build` | Rebuild image (pulls latest OpenClaw from npm) |
| `docker compose logs -f` | Stream container logs in real-time |
| `docker compose down` | Stop container (preserves config + data) |
| `docker compose down -v` | Full reset: stop + delete volumes (config erased) |
| `docker exec openclaw openclaw --help` | Run OpenClaw commands inside container |
| `docker exec openclaw sh` | Debug shell inside container |

## Workflow

**First time:** `./setup.sh` → `docker compose up -d` → `./post-setup.sh`

**Subsequent runs:** `docker compose up -d` (auto-restarts via `unless-stopped` policy)

**After config changes:** Update container (`docker compose up -d`) or reset (`docker compose down -v` + re-run setup)

## Architecture

**Entrypoint logic (`docker-entrypoint.sh`):**
- Config exists (`/root/.openclaw/openclaw.json`) → `openclaw gateway`
- No config + TTY → `openclaw onboard` (interactive setup wizard)
- No config + no TTY → show instructions, exit 1

**Dockerfile:**
- Install script uses `|| true` because it may prompt interactively during build (no TTY) — this is intentional, not a bug
- A separate `openclaw --version` layer verifies installation actually succeeded
- Build-time env vars: `OPENCLAW_NO_PROMPT=1`, `OPENCLAW_INSTALL_METHOD=npm`, `CI=true`


## Configuration

### .env Setup
- `.env` is gitignored (secrets)
- Created from `.env.example` on first run
- `OPENCLAW_GATEWAY_TOKEN` **must** match the token in container's `/root/.openclaw/openclaw.json` for dashboard auth

### Token Sync
`post-setup.sh` extracts the token from the running container:
```bash
docker exec openclaw grep -o '"token": "[^"]*"' /root/.openclaw/openclaw.json
```
Then updates `.env` and prints the dashboard URL. Run after:
- Initial setup (`./setup.sh`)
- Container reset (`docker compose down -v`)
- Any manual config changes inside the container

## Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| `docker compose up -d` fails with "setup required" | No config file in persistent volume | Run `./setup.sh` first (interactive setup) |
| Dashboard returns 401 Unauthorized | `.env` token doesn't match container token | Run `./post-setup.sh` to sync |
| `post-setup.sh` fails with "Could not get token" | Container not running or config incomplete | Check logs with `docker compose logs -f` |
| Gateway won't start after editing config | Config JSON syntax error | Validate JSON: `docker exec openclaw cat /root/.openclaw/openclaw.json \| jq .` |
| Build fails "openclaw --version" | Install script didn't complete | Check Dockerfile build logs; may need `docker compose build --no-cache` |

## Debugging

```bash
# View container logs
docker compose logs -f openclaw

# Inspect running container
docker exec openclaw ps aux              # Process list
docker exec openclaw env | sort          # Environment variables
docker exec openclaw ls -la /root/.openclaw  # Config directory

# Manual config inspection
docker exec openclaw cat /root/.openclaw/openclaw.json | jq .

# Shell access
docker exec -it openclaw sh

# Check gateway health
curl -i http://127.0.0.1:18789/health   # If gateway exposes health endpoint
```

## Architecture Notes

**Entry point logic** (`docker-entrypoint.sh`):
1. If `/root/.openclaw/openclaw.json` exists → start gateway (`openclaw gateway`)
2. Else if TTY available → interactive setup (`openclaw onboard`)
3. Else → error with instructions (typically means `docker compose run` needed instead of `up`)

**Why `|| true` in Dockerfile?** The install script may fail after downloading (no TTY in build context). The separate `openclaw --version` layer verifies actual success or fails the build.

**Network mode `host`** means:
- No port mapping needed; gateway directly binds to `127.0.0.1:18789`
- Containers can reach host services; useful for webhooks/callbacks
- WSL2 consideration: host network shares the Linux VM's network stack
