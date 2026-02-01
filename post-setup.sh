#!/bin/bash
set -e

# Create .env from template if it doesn't exist
if [ ! -f .env ]; then
  cp .env.example .env
  echo ".env created from .env.example"
fi

TOKEN=$(docker exec openclaw grep -o '"token": "[^"]*"' /root/.openclaw/openclaw.json | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
  echo "Error: Could not get token from container"
  exit 1
fi

sed -i "s/^OPENCLAW_GATEWAY_TOKEN=.*/OPENCLAW_GATEWAY_TOKEN=$TOKEN/" .env

echo ""
echo "Token updated in .env"
echo ""
echo "Dashboard:"
echo "http://127.0.0.1:18789/?token=$TOKEN"
echo ""
