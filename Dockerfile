ARG CADDY_VERSION=2.7.6
ARG OVH_VERSION=v0.3.0

FROM caddy:${CADDY_VERSION}-builder AS builder

ARG OVH_VERSION

RUN xcaddy build \
    --with github.com/caddy-dns/ovh@${OVH_VERSION} \
    --with github.com/mholt/caddy-webdav

FROM caddy:${CADDY_VERSION}

# Installa bash e strumenti utili per il debug
RUN apk add --no-cache \
    bash \
    bind-tools \
    curl \
    ca-certificates

COPY --from=builder /usr/bin/caddy /usr/bin/caddy

LABEL org.opencontainers.image.title="Caddy with OVH DNS Provider"
LABEL org.opencontainers.image.description="Caddy server with OVH DNS challenge support, WebDAV plugin and debugging tools"
LABEL org.opencontainers.image.source="https://github.com/felipeleon73/caddy-ovh"

# Imposta bash come shell predefinita

SHELL ["/bin/bash", "-c"]
