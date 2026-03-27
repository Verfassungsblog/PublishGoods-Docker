#!/bin/bash
set -eu

cp /config/rendering.toml /data/server/config/local.toml

# PublishGoods starten
echo "🚀 Starte PublishGoods Rendering Server"
cd /data/server
exec gosu publishgoods ./PublishGoods-Rendering-Server
