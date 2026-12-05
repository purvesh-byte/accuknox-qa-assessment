# Use Ubuntu 24.04 LTS as the base operating system image
FROM ubuntu:24.04

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install required system packages: fortune-mod, fortunes-min, cowsay, netcat-openbsd, socat, and bash
# Clean up apt caches immediately after installation to reduce the container image layer size
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        fortune-mod \
        fortunes-min \
        cowsay \
        netcat-openbsd \
        socat \
        bash && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Ensure /usr/games (where fortune and cowsay binaries reside on Ubuntu) is in the system PATH
ENV PATH="/usr/games:${PATH}"

# Create a dedicated non-root system user and group named 'wisecow' for enhanced container security
RUN groupadd -r wisecow && useradd -r -g wisecow -d /app -s /bin/bash wisecow

# Set the working directory inside the container
WORKDIR /app

# Copy the original wisecow.sh and the new robust socat handler script into the working directory
COPY --chown=wisecow:wisecow wisecow.sh /app/wisecow.sh
COPY --chown=wisecow:wisecow wisecow-handler.sh /app/wisecow-handler.sh

# Make sure both application scripts are executable and ensure /app is owned by the wisecow user
RUN chmod +x /app/wisecow.sh /app/wisecow-handler.sh && \
    chown wisecow:wisecow /app

# Switch to the non-root 'wisecow' user for secure runtime execution
USER wisecow

# Expose TCP port 4499 where the socat HTTP server listens
EXPOSE 4499

# Run socat in forking mode to handle concurrent/rapid sequential connections via wisecow-handler.sh
ENTRYPOINT ["socat", "TCP-LISTEN:4499,reuseaddr,fork", "EXEC:/app/wisecow-handler.sh"]
