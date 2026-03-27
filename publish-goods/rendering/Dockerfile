FROM debian:unstable-slim

# System-Pakete installieren
RUN apt-get update && apt-get install -y \
    bash \
    curl \
    unzip \
    python3-pip \
    python3-venv \
    npm \
    libpango-1.0-0 \
    libharfbuzz0b \
    libpangoft2-1.0-0 \
    libharfbuzz-subset0 \
    bubblewrap \
    openssl \
    file \
    sed \
    ca-certificates \
    libssl3 \
    gosu \
    libgcc-s1 \
    libc6 \
    zlib1g \
    # Chromium-Abhängigkeiten:
    libnspr4 \
    libnss3 \
    libatk1.0-0 \
    libatk-bridge2.0-0 \
    libcups2 \
    libxkbcommon0 \
    libxcomposite1 \
    libxdamage1 \
    libxfixes3 \
    libxrandr2 \
    libgbm1 \
    libasound2t64 \
    libpangocairo-1.0-0 \
    fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

# Dateien kopieren
ADD entrypoint.sh /entrypoint.sh

RUN groupadd -g 4363 publishgoods \
    && useradd -m -u 4362 -g publishgoods publishgoods \
    && mkdir /data \
    && curl -L "https://github.com/Verfassungsblog/PublishGoods-Rendering-Server/releases/latest/download/publishgoods-rendering-server-bundled-x86_64-unknown-linux-gnu.tar.gz" -o "/data/publishgoods-server-bundled.tar.gz" \
    && mkdir /data/server \
    && tar -xzf "/data/publishgoods-server-bundled.tar.gz" -C "/data/server" \
    && chown -R publishgoods:publishgoods /data \
    && cd /data/server/rendering-envs \
    && rm -R weasyprint vivliostyle pandoc \
    && gosu publishgoods sh ./setup.sh \
    && chmod +x /entrypoint.sh

EXPOSE 6969

ENTRYPOINT ["/bin/bash", "/entrypoint.sh"]
