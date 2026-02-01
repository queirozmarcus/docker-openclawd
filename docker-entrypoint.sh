#!/bin/bash
set -e

CONFIG_FILE="/root/.openclaw/openclaw.json"

# Caso 1: Config existe → rodar gateway
if [ -f "$CONFIG_FILE" ]; then
  echo ""
  echo "Starting OpenClaw Gateway..."
  echo ""
  exec openclaw gateway

# Caso 2: Sem config + TTY disponivel → setup interativo
elif [ -t 0 ]; then
  echo ""
  echo "Starting OpenClaw Setup..."
  echo ""
  exec openclaw onboard

# Caso 3: Sem config + sem TTY → mostrar instrucoes
else
  echo ""
  echo "OpenClaw setup required!"
  echo ""
  echo "Run interactive setup first:"
  echo "  docker compose run --rm openclaw"
  echo ""
  echo "Then start the gateway:"
  echo "  docker compose up -d"
  echo ""
  exit 1
fi
