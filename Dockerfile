FROM ghcr.io/paperless-ngx/paperless-ngx:3.6.2@sha256:c73251886e7a45378371a3995a8dd29868e2e0473b02caf8c1da40f24df52628 AS rebuilt

LABEL org.opencontainers.image.source="https://github.com/home-ops/paperless-ngx" \
      org.opencontainers.image.description="Paperless-ngx rebuilt with current Debian package updates; supports arbitrary non-zero numeric UID/GID when writable paths are prepared" \
      io.home-ops.paperless-ngx.uid-gid-support="arbitrary-nonzero-numeric"

RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

FROM rebuilt AS nonroot
USER 1000:1000

FROM rebuilt
