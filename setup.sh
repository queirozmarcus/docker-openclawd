#!/bin/bash
set -e

echo ""
echo "OpenClaw Docker Setup"
echo "====================="
echo ""

echo "Running setup..."
docker compose run --rm openclaw

echo ""
echo "Setup completed!"
echo ""
echo "Next steps:"
echo "  docker compose up -d"
echo "  ./post-setup.sh"
echo ""
