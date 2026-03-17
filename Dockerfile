FROM node:22-slim

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    git \
    chromium \
    && rm -rf /var/lib/apt/lists/*

# Install OpenClaw during build
# Note: The install script may fail after installation when trying to run
# interactive setup (no TTY in Docker build). We verify installation separately.
RUN export OPENCLAW_NO_PROMPT=1 && \
    export OPENCLAW_INSTALL_METHOD=npm && \
    export NPM_LOGLEVEL=error && \
    export CI=true && \
    (curl -fsSL https://openclaw.ai/install.sh | bash || true)

# Verify OpenClaw was actually installed (fail build if not)
RUN openclaw --version

# Create init script
COPY docker-entrypoint.sh /
RUN chmod +x /docker-entrypoint.sh

# Configure runtime
VOLUME /root/.openclaw
EXPOSE 18789

# Run with entrypoint (auto-detect: interactive on first run, gateway after)
ENTRYPOINT ["/docker-entrypoint.sh"]
