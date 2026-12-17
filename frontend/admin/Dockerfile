# The build context is the REPOSITORY ROOT, not frontend/admin/, because the app depends on the
# workspace packages under frontend/packages/ which live outside frontend/admin/, and on the alias
# map in backend/scripts/. The image mirrors that layout under /repo.
#
#   docker build -f frontend/admin/Dockerfile -t aventurette-admin .
#
# The API URL is not built in: the container writes it to config.js when it starts, from its
# API_URL (docker-entrypoint.d/), so one image runs on every environment.

# -----------------------
# 1. Build stage
# -----------------------
FROM node:alpine AS builder

WORKDIR /repo/frontend

# Manifests first, so the dependency layer is cached independently of source changes.
# Every workspace member's package.json is needed for `npm ci` to resolve the workspace.
COPY frontend/package.json frontend/package-lock.json ./
COPY frontend/packages/core/package.json packages/core/
COPY frontend/packages/pocketbase/package.json packages/pocketbase/
COPY frontend/packages/ui/package.json packages/ui/
COPY frontend/admin/package.json admin/
RUN npm ci

# Source. vite.config.ts reads its aliases from backend/scripts/aliases.mjs, which resolves
# them against ../../frontend, hence the mirrored layout.
COPY backend/scripts/aliases.mjs /repo/backend/scripts/
COPY frontend/packages/ packages/
COPY frontend/admin/ admin/

# Bundle only: the typecheck (which covers the specs, hence needs tests/) is CI's job, see
# .github/workflows/check.yml.
RUN npm exec --workspace @aventurette/admin -- vite build


# -----------------------
# 2. Production stage
# -----------------------
FROM nginx:alpine

# Reached only through kamal-proxy, which terminates TLS (backend/kamal/admin.yml), so no TLS
# and no port published to the host.

# Remove default nginx static files
RUN rm -rf /usr/share/nginx/html/*

# Copy built app from builder
COPY --from=builder /repo/frontend/admin/dist /usr/share/nginx/html

# SPA routing: unknown paths must fall back to index.html or deep links 404.
COPY frontend/admin/nginx.conf /etc/nginx/conf.d/default.conf

# Writes config.js from API_URL. The base image's entrypoint runs everything in here before
# starting nginx.
COPY --chmod=755 frontend/admin/docker-entrypoint.d/ /docker-entrypoint.d/

# The commit the image was built from, which the deploy workflow passes; empty in a local build.
# Last, so a new commit rebuilds this layer only.
ARG APP_COMMIT=""
ENV APP_COMMIT=$APP_COMMIT

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
