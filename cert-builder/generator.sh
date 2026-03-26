#!/bin/bash
set -e

CERTS_DIR="/certs"
CA_DIR="$CERTS_DIR/ca"
CONFIG_OUT="/config/default.toml"

# Feste Container
STATIC_CONTAINERS=(
  "publish-goods-main"
  "publish-goods-rendering"
)

# ─────────────────────────────────────────────
# CA erstellen (nur wenn noch nicht vorhanden)
# ─────────────────────────────────────────────
setup_ca() {
  echo "[CA] Initialisiere CA in $CA_DIR ..."
  mkdir -p "$CA_DIR/db.certs"
  touch "$CA_DIR/db.index"
  echo "01" > "$CA_DIR/db.serial"

  cat > "$CA_DIR/ca.conf" <<'EOF'
[ca]
default_ca = default

[default]
dir                = .
certs              = $dir
new_certs_dir      = $dir/db.certs
database           = $dir/db.index
serial             = $dir/db.serial
certificate        = $dir/root.crt
private_key        = $dir/root.key
default_days       = 3650
default_crl_days   = 30
default_md         = sha256
preserve           = no
policy             = default_policy

[default_policy]
countryName            = optional
stateOrProvinceName    = optional
localityName           = optional
organizationName       = supplied
organizationalUnitName = supplied
commonName             = supplied
emailAddress           = optional

[crl_ext]
authorityKeyIdentifier = keyid:always

[usr_cert]
basicConstraints       = CA:FALSE
keyUsage               = digitalSignature, keyEncipherment
extendedKeyUsage       = clientAuth, serverAuth
authorityKeyIdentifier = keyid,issuer
subjectKeyIdentifier   = hash
subjectAltName         = $ENV::SAN
EOF

  echo "[CA] Generiere CA-Schlüssel und Root-Zertifikat ..."
  openssl ecparam -name prime256v1 -genkey -noout \
    -out "$CA_DIR/root.key"

  openssl req -new -x509 \
    -key "$CA_DIR/root.key" \
    -out "$CA_DIR/root.crt" \
    -days 3650 -sha256 \
    -subj "/O=MyOrg/OU=MyCA/CN=MyRootCA"

  echo "[CA] Generiere CRL ..."
  (
    cd "$CA_DIR"
    export SAN="DNS:ca"
    openssl ca -config ca.conf -gencrl -out crl.pem -batch
    openssl crl -in crl.pem -out crl.der -outform DER
  )
  
  chmod 644 "$CA_DIR/root.crt" "$CA_DIR/crl.der"

  echo "[CA] CA erfolgreich erstellt."
}

# ─────────────────────────────────────────────
# Zertifikat erstellen
# ─────────────────────────────────────────────
create_cert() {
  local name="$1"
  local cert_dir="$CERTS_DIR/$name"

  echo "[CERT] Erstelle Zertifikat für: $name"
  mkdir -p "$cert_dir"

  openssl ecparam -name prime256v1 -genkey -noout \
    -out "$cert_dir/client.key"

  openssl req -new \
    -key "$cert_dir/client.key" \
    -out "$cert_dir/client.csr" \
    -sha256 \
    -subj "/O=MyOrg/OU=Services/CN=$name"

  (
    cd "$CA_DIR"
    export SAN="DNS:$name"
    openssl ca -config ca.conf \
      -in "$cert_dir/client.csr" \
      -out "$cert_dir/client.crt" \
      -days 3650 \
      -extensions usr_cert \
      -batch
  )

  cp "$CA_DIR/root.crt" "$cert_dir/ca.crt"
  
  # Berechtigungen setzen
  chmod 644 "$cert_dir/client.crt" "$cert_dir/ca.crt"
  chmod 644 "$cert_dir/client.key" 
  
  echo "[CERT] Zertifikat für $name erstellt."
}

# ─────────────────────────────────────────────
# Configs generieren
# ─────────────────────────────────────────────
generate_config() {
  echo "[CONFIG] Generiere $CONFIG_OUT ..."

  local main_cert_dir="$CERTS_DIR/publish-goods-main"
  local rendering_cert_dir="$CERTS_DIR/publish-goods-rendering"

  cat > "$CONFIG_OUT" <<EOF
app_title = "Publish Goods"
project_cache_time = 1800
#WARNING: CURRENTLY NOT USED IN ALL PLACES, leave it on data for now
data_path = "data"
file_lock_timeout = 1000
backup_to_file_interval = 20
max_connections_to_rendering_server = 30
max_import_threads = 10
zotero_translation_server = "https://translation-server.anghenfil.de"

ca_cert_path = "$main_cert_dir/ca.crt"
client_cert_path = "$main_cert_dir/client.crt"
client_key_path = "$main_cert_dir/client.key"
revocation_list_path = "$CA_DIR/crl.der"

[[export_servers]]
hostname = "publish-goods-rendering"
port = 6969
domain_name = "publish-goods-rendering"
EOF

  echo "[CONFIG] default.toml erfolgreich generiert."

  # Einzige Rendering-Config für alle Replicas
  echo "[CONFIG] Generiere rendering.toml ..."
  cat > "/config/rendering.toml" <<EOF
bind_to_host = "[::]"
port = "6969"
ca_cert_path = "$rendering_cert_dir/ca.crt"
client_cert_path = "$rendering_cert_dir/client.crt"
client_key_path = "$rendering_cert_dir/client.key"
revocation_list_path = "$CA_DIR/crl.der"
temp_template_path = "templates"
max_rendering_threads = 30
EOF

  echo "[CONFIG] rendering.toml erfolgreich generiert."
}

# ─────────────────────────────────────────────
# Hauptlogik
# ─────────────────────────────────────────────
echo "[INFO] Starte Zertifikatsgenerierung ..."

if [ ! -f "$CA_DIR/root.crt" ]; then
  setup_ca
else
  echo "[CA] CA bereits vorhanden, überspringe Initialisierung."
fi

for container in "${STATIC_CONTAINERS[@]}"; do
  if [ ! -f "$CERTS_DIR/$container/client.crt" ]; then
    create_cert "$container"
  else
    echo "[CERT] Zertifikat für $container bereits vorhanden, überspringe."
  fi
done

generate_config

echo ""
echo "✓ Fertig. Zertifikate für ${#STATIC_CONTAINERS[@]} Container bereit:"
for container in "${STATIC_CONTAINERS[@]}"; do
  echo "   - $container"
done
