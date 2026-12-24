FROM ghcr.io/paperless-ngx/paperless-ngx:3.6.3@sha256:51992fd0d2b070a52c55b389025ee13d80991f05828f3c07b360e15d6a58b517 AS rebuilt

LABEL org.opencontainers.image.source="https://github.com/home-ops/paperless-ngx" \
      org.opencontainers.image.description="Paperless-ngx rebuilt with current Debian package updates; supports arbitrary non-zero numeric UID/GID when writable paths are prepared" \
      io.home-ops.paperless-ngx.uid-gid-support="arbitrary-nonzero-numeric"

RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

FROM rebuilt AS nonroot
USER 1000:1000

FROM rebuilt
