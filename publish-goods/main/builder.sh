#!/bin/bash
set -eu

# Zielverzeichnisse
DIR="/app"
SERVER_DIR="/app/result"

# Release URL
RELEASE_URL="https://github.com/Verfassungsblog/PublishGoods/releases/latest/download/publishgoods-bundled-x86_64-unknown-linux-musl.tar.gz"

# Dateiname der Release-Datei
ARCHIVE_NAME="publishgoods-bundled.tar.gz"
ARCHIVE_PATH="$DIR/$ARCHIVE_NAME"

# Release herunterladen
echo "⬇️ Lade Release herunter..."
curl -L "$RELEASE_URL" -o "$ARCHIVE_PATH"

# Prüfen ob SERVER_DIR leer ist
if [ -z "$(ls -A "$SERVER_DIR")" ]; then
    echo "📦 SERVER_DIR ist leer – entpacke direkt nach $SERVER_DIR"
    tar -xzf "$ARCHIVE_PATH" -C "$SERVER_DIR"

    echo "🔐 Generiere secret_key in Rocket.toml"
    cd "$SERVER_DIR"
    sed -i "s|secret_key *= *\"\"|secret_key= \"$(openssl rand -base64 32)\"|" Rocket.toml
    sed -i 's/address = "127.0.0.1"/address = "0.0.0.0"/g' Rocket.toml
else
    echo "🔄 SERVER_DIR ist nicht leer – führe update.sh aus"
    /update.sh "$ARCHIVE_PATH" "$SERVER_DIR"
fi
