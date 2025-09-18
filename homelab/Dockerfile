FROM ghcr.io/runatlantis/atlantis:v0.35.1

# Switch to root to install terragrunt
USER root

# Install terragrunt
RUN apk add --no-cache curl && \
    curl -L https://github.com/gruntwork-io/terragrunt/releases/download/v0.53.2/terragrunt_linux_amd64 -o /usr/local/bin/terragrunt && \
    chmod +x /usr/local/bin/terragrunt && \
    apk del curl

# Switch back to atlantis user
USER atlantis