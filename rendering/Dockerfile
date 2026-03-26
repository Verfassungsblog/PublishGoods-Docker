FROM debian:unstable-slim

# System-Pakete installieren
RUN apt-get update && apt-get install -y \
    bash \
    curl \
    python3-pip \
    libpango-1.0-0 \
    libharfbuzz0b \
    libpangoft2-1.0-0 \
    libharfbuzz-subset0 \
    openssl \
    file \
    sed \
    ca-certificates \
    libssl3 \
    libgcc-s1 \
    libc6 \
    zlib1g \
    && rm -rf /var/lib/apt/lists/*

# Dateien kopieren
ADD entrypoint.sh /entrypoint.sh


RUN groupadd -g 4363 publishgoods \
    && useradd -m -u 4362 -g publishgoods publishgoods \
    && mkdir /data \
    && curl -L "https://github.com/Verfassungsblog/PublishGoods-Rendering-Server/releases/latest/download/publishgoods-rendering-server-bundled.tar.gz" -o "/data/publishgoods-server-bundled.tar.gz" \
    && mkdir /data/server \
    && tar -xzf "/data/publishgoods-server-bundled.tar.gz" -C "/data/server" \
    && chown -R publishgoods:publishgoods /data \
    && chmod +x /entrypoint.sh

# Change user
USER publishgoods

EXPOSE 6969

ENTRYPOINT ["/bin/bash", "/entrypoint.sh"]
