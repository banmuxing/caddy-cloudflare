# syntax=docker/dockerfile:1

# Keep the Caddy base version explicit and reproducible.
# Update this value when publishing a new Caddy release.
ARG CADDY_VERSION=2.11.9
ARG CLOUDFLARE_PLUGIN_VERSION=v0.2.4

FROM caddy:${CADDY_VERSION}-builder-alpine AS builder

ARG CADDY_VERSION
ARG CLOUDFLARE_PLUGIN_VERSION

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    xcaddy build \
      --with github.com/caddy-dns/cloudflare@${CLOUDFLARE_PLUGIN_VERSION} \
      --output /usr/bin/caddy

FROM caddy:${CADDY_VERSION}-alpine

LABEL org.opencontainers.image.title="Caddy with Cloudflare DNS"
LABEL org.opencontainers.image.description="Official Caddy image with the Cloudflare DNS provider module compiled in."
LABEL org.opencontainers.image.source="https://github.com/banmuxing/caddy-cloudflare"
LABEL org.opencontainers.image.licenses="Apache-2.0"

COPY --from=builder /usr/bin/caddy /usr/bin/caddy

# Fail the build if the expected DNS provider module is missing.
RUN caddy list-modules | grep -Fxq 'dns.providers.cloudflare'

EXPOSE 80 443 443/udp

ENTRYPOINT ["caddy"]
CMD ["run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
