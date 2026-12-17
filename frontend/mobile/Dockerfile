# The clients' app, built for the web and served by its own nginx. The build context is
# frontend/mobile/ (see .github/workflows/deploy.yml): unlike the admin app, it depends on nothing outside
# its own folder.
#
#   docker build -t aventurette-app frontend/mobile
#
# The API URL is not built in: the container writes it to config.js when it starts, from its
# API_URL (deploy/docker-entrypoint.d/), so one image runs on every environment.

# -----------------------
# 1. Build stage
# -----------------------
FROM debian:bookworm-slim AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*

# Pinned, so a deploy builds with the same Flutter as CI (.github/workflows/check.yml). There is
# no official image, and the community ones lag behind the version pubspec.lock needs.
ARG FLUTTER_VERSION=3.50.1
RUN git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:$PATH"
# Fetches the Dart SDK and the web engine once, in a layer of its own.
RUN flutter config --no-analytics --enable-web && flutter precache --web

WORKDIR /app

# Manifests first, so the dependency layer is cached independently of source changes.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# The slang translations (lib/ui/i18n/*.g.dart) are committed, so no generation step.
COPY . .

RUN flutter build web --release


# -----------------------
# 2. Production stage
# -----------------------
FROM nginx:alpine

# Reached only through kamal-proxy, which terminates TLS (backend/kamal/app.yml), so no TLS
# and no port published to the host.
RUN rm -rf /usr/share/nginx/html/*
COPY --from=builder /app/build/web /usr/share/nginx/html
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf

# Writes config.js from API_URL. The base image's entrypoint runs everything in here before
# starting nginx.
COPY --chmod=755 deploy/docker-entrypoint.d/ /docker-entrypoint.d/

# The commit the image was built from, which the deploy workflow passes; empty in a local build.
# Last, so a new commit rebuilds this layer only.
ARG APP_COMMIT=""
ENV APP_COMMIT=$APP_COMMIT

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
