FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# -----------------------------
# Base system & tools
# -----------------------------
RUN apt-get update && apt-get install -y \
    ca-certificates \
    curl \
    wget \
    git \
    gnupg \
    lsb-release \
    python3 \
    python3-pip \
    clamav \
    clamav-freshclam \
    yara \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------
# Update ClamAV signatures
# -----------------------------
RUN freshclam

# -----------------------------
# Install Trivy (official repo)
# -----------------------------
RUN curl -fsSL https://aquasecurity.github.io/trivy-repo/deb/public.key \
    | gpg --dearmor -o /usr/share/keyrings/trivy.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" \
    > /etc/apt/sources.list.d/trivy.list && \
    apt-get update && \
    apt-get install -y trivy && \
    rm -rf /var/lib/apt/lists/*

# -----------------------------
# Install TruffleHog (latest v3)
# -----------------------------
RUN apt-get update && apt-get install -y pipx && \
    pipx install trufflehog && \
    ln -s /root/.local/bin/trufflehog /usr/local/bin/trufflehog && \
    rm -rf /var/lib/apt/lists/*

# Ensure all standard binary paths are visible
ENV PATH="/usr/local/bin:/usr/bin:/bin"

# -----------------------------
# YARA rules (community)
# -----------------------------
RUN git clone --depth=1 https://github.com/Yara-Rules/rules.git /opt/yara-rules

# -----------------------------
# Scanner script
# -----------------------------
COPY scan.sh /scan.sh
RUN chmod +x /scan.sh

WORKDIR /scan
ENTRYPOINT ["/scan.sh"]
