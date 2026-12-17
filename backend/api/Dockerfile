# PocketBase, compiled from backend/api/. The build context is backend/api/ (see compose.yml and
# .github/workflows/deploy.yml), so every path below is relative to that folder.
#
#   docker build -t aventurette-api ./backend/api

# -----------------------
# 1. Build stage
# -----------------------
FROM golang:1.27-alpine AS builder

WORKDIR /src

# Manifests first, so the module cache layer survives source changes.
COPY go.mod go.sum ./
RUN go mod download

COPY . .

# The SQLite driver (modernc.org/sqlite) is pure Go, so the binary can be static.
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/pocketbase .


# -----------------------
# 2. Production stage
# -----------------------
FROM alpine:latest

# ca-certificates for outgoing TLS (mailer, OAuth providers), tzdata for cron schedules.
RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app
COPY --from=builder /out/pocketbase ./pocketbase

# Backing up and restoring pb_data, run in a container of this image by scripts/deploy.sh and by
# hand (docs/deploying/first-setup.md).
COPY --chmod=755 deploy/backup.sh deploy/restore.sh ./

# pb_data is bind-mounted from the host — it holds the database, uploaded files and settings.
# /backups too, for the archives of backup.sh (backend/kamal/api.yml).
VOLUME /app/pb_data

# The commit the image was built from, which the deploy workflow passes; empty in a local build.
# Last, so a new commit rebuilds this layer only.
ARG APP_COMMIT=""
ENV APP_COMMIT=$APP_COMMIT

EXPOSE 8090

# Registered migrations under backend/api/migrations are applied on start. Automigrate is off in a
# compiled binary (see main.go), which is what we want in production: schema changes are
# committed as migration files, never written by the running server.
CMD ["./pocketbase", "serve", "--http=0.0.0.0:8090"]
