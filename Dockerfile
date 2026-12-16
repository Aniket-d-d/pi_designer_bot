# Use Node.js 24 on a lightweight Debian Linux image
FROM node:24-bookworm-slim

# Install essential development utilities
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    bash \
    git \
    ripgrep \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create a dedicated non-root user
RUN useradd --create-home --uid 10001 agent

# Install Pi coding agent
RUN npm install -g --ignore-scripts \
    @earendil-works/pi-coding-agent@1.10.0

# Create the isolated workspace
RUN mkdir -p /workspace /home/agent/.pi/agent && \
    chown -R agent:agent /workspace /home/agent

# Set environment variables
ENV HOME=/home/agent

# Set default working directory
WORKDIR /workspace

# Run as an unprivileged user
USER 10001:10001

# Start in Bash; launch Pi manually
CMD ["bash"]
