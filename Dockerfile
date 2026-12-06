
# syntax=docker/dockerfile:1

# ==========================================
# Version settings
# ==========================================

# Docker 官方 Caddy 镜像版本：这里不需要 v 前缀
ARG CADDY_VERSION=2.11.9

# Cloudflare DNS 插件版本
ARG CLOUDFLARE_PLUGIN_VERSION=v0.2.4


# ==========================================
# Stage 1: Build Caddy with Cloudflare plugin
# ==========================================

FROM caddy:${CADDY_VERSION}-builder-alpine AS builder

ARG CADDY_VERSION
ARG CLOUDFLARE_PLUGIN_VERSION

# 编译 Caddy，并集成 Cloudflare DNS 插件
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    xcaddy build v${CADDY_VERSION} \
      --with github.com/caddy-dns/cloudflare@${CLOUDFLARE_PLUGIN_VERSION} \
      --output /usr/bin/caddy


# ==========================================
# Stage 2: Runtime image
# ==========================================

FROM caddy:${CADDY_VERSION}-alpine

LABEL org.opencontainers.image.title="Caddy with Cloudflare DNS"
LABEL org.opencontainers.image.description="Caddy with Cloudflare DNS provider plugin."
LABEL org.opencontainers.image.source="https://github.com/banmuxing/caddy-cloudflare"
LABEL org.opencontainers.image.licenses="Apache-2.0"

# 复制编译好的 Caddy
COPY --from=builder /usr/bin/caddy /usr/bin/caddy

# 验证 Cloudflare DNS 模块是否存在
RUN caddy list-modules | grep -Fxq 'dns.providers.cloudflare'

# Caddy 默认端口
EXPOSE 80 443 443/udp

ENTRYPOINT ["caddy"]

CMD ["run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
