# Builder Stage
FROM alpine:latest AS builder

WORKDIR /app

# System-Pakete installieren
RUN apk add --no-cache curl tar bash sed openssl

# Arbeitsverzeichnisse vorbereiten
RUN mkdir /app/result

# Dateien kopieren
COPY builder.sh .
COPY update.sh .

# Rechte setzen
RUN chmod +x /app/builder.sh /app/update.sh

# Builder.sh aufrufen
RUN /app/builder.sh

# Stage 2
FROM scratch
COPY --from=builder /app/result /app

WORKDIR /app
EXPOSE 8000

ENTRYPOINT ["/app/PublishGoods"]
