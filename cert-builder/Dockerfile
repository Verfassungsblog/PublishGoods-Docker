# Builder Stage
FROM alpine:latest

# System-Pakete installieren
RUN apk add --no-cache tar bash openssl

# Dateien kopieren
COPY generator.sh /generator.sh

# Rechte setzen
RUN chmod +x /generator.sh

# Script ausführen
ENTRYPOINT ["bash", "/generator.sh"]
