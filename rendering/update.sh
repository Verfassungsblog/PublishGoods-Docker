#!/bin/sh

# Überprüfen, ob die richtige Anzahl von Argumenten bereitgestellt wird
if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <update-file.tar.gz> <target-directory>"
  exit 1
fi

# Argumente Variablen zuweisen
UPDATE_FILE=$1
TARGET_DIR=$2

# Überprüfen, ob die Update-Datei existiert
if [ ! -f "$UPDATE_FILE" ]; then
  echo "Error: Update file $UPDATE_FILE does not exist."
  exit 1
fi

# Überprüfen, ob das Zielverzeichnis existiert
if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: Target directory $TARGET_DIR does not exist."
  exit 1
fi

# Temporäres Verzeichnis erstellen, um das Archiv zu extrahieren
TEMP_DIR=$(mktemp -d)

# Extrahiere die Update-Datei in das temporäre Verzeichnis
tar -xzf "$UPDATE_FILE" -C "$TEMP_DIR"

# Kopiere die extrahierten Dateien in das Zielverzeichnis, aber überspringe Rocket.toml falls vorhanden
for file in "$TEMP_DIR"/*; do
  if [ "$(basename "$file")" = "Rocket.toml" ] && [ -f "$TARGET_DIR/Rocket.toml" ]; then
    echo "Skipping Rocket.toml to avoid overwriting."
  else
    cp -r "$file" "$TARGET_DIR"/
  fi
done

# Bereinigung: Temporäres Verzeichnis entfernen
rm -rf "$TEMP_DIR"
