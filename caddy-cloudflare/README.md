# Caddy Cloudflare

[![Build and publish Docker image](https://github.com/banmuxing/caddy-cloudflare/actions/workflows/docker-publish.yml/badge.svg)](https://github.com/banmuxing/caddy-cloudflare/actions/workflows/docker-publish.yml)

A small custom Caddy Docker image with the **Cloudflare DNS provider** compiled in.

- Image: `banmuxing/caddy-cloudflare`
- Included module: `dns.providers.cloudflare`
- Platforms: `linux/amd64`, `linux/arm64`
- Build: GitHub Actions
- Registry: Docker Hub

## Pull

```bash
docker pull banmuxing/caddy-cloudflare:latest
```

Pin a specific release for predictable production deployments:

```bash
docker pull banmuxing/caddy-cloudflare:2.11.9
```

## Verify the module

```bash
docker run --rm banmuxing/caddy-cloudflare:latest \
  caddy list-modules | grep cloudflare
```

Expected output:

```text
dns.providers.cloudflare
```

## Cloudflare API token

Create a Cloudflare API Token with these permissions, scoped to only the zone(s) Caddy will manage:

- `Zone / Zone / Read`
- `Zone / DNS / Edit`

Use an API Token, not the Global API Key. Keep the token out of your Caddyfile and source repository.

Example environment file:

```dotenv
CLOUDFLARE_API_TOKEN=replace_with_your_token
```

Do not commit `.env` files or real tokens to GitHub.

## Example Caddyfile

```caddyfile
{
    email you@example.com
    https_port 9443
}

app.example.com {
    tls {
        dns cloudflare {env.CLOUDFLARE_API_TOKEN}
    }

    reverse_proxy 192.168.0.100:8080
}
```

The `https_port 9443` option changes Caddy's internal HTTPS listener port. Your router, Cloudflare DNS/proxy settings, firewall and client URL must be configured consistently. DNS-01 validation itself does not require inbound port 80 or 443.

## Unraid / Docker Compose example

This is a starting template. Adapt the Caddyfile and upstream addresses to your own LAN.

```yaml
services:
  caddy:
    image: banmuxing/caddy-cloudflare:latest
    container_name: caddy
    restart: unless-stopped
    network_mode: host
    environment:
      CLOUDFLARE_API_TOKEN: ${CLOUDFLARE_API_TOKEN}
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - ./data:/data
      - ./config:/config
```

Create a `.env` file beside the Compose file:

```dotenv
CLOUDFLARE_API_TOKEN=replace_with_your_token
```

Create persistent directories before starting:

```bash
mkdir -p data config
docker compose up -d
```

Back up `/data` and `/config`; they contain Caddy state and certificate material.

## Publishing

The repository's GitHub Actions workflow builds and publishes multi-platform images to Docker Hub.

Add these **GitHub repository Actions secrets**:

| Secret | Value |
|---|---|
| `DOCKERHUB_USERNAME` | Your Docker Hub username |
| `DOCKERHUB_TOKEN` | A Docker Hub access token with Read & Write permission |

Create the public Docker Hub repository named `caddy-cloudflare` under the matching Docker Hub account.

The workflow publishes:

- `latest` when changes are pushed to the `main` branch
- Version tags such as `2.11.9` and `2.11` when a Git tag such as `v2.11.9` is pushed
- A manually selected Caddy version when the workflow is run from the Actions tab

### Release a new Caddy version

1. Update the default `CADDY_VERSION` in `Dockerfile`.
2. Update the default version in `.github/workflows/docker-publish.yml`.
3. Commit and push to `main` to refresh `latest`.
4. Create and push a matching Git tag, for example:

```bash
git tag v2.11.9
git push origin v2.11.9
```

Dependabot checks Docker base images and GitHub Actions weekly and can open update pull requests.

## Build locally on Windows

Install Docker Desktop with WSL 2 backend, then open PowerShell in this repository:

```powershell
docker buildx build --platform linux/amd64 -t banmuxing/caddy-cloudflare:local --load .
docker run --rm banmuxing/caddy-cloudflare:local caddy list-modules | Select-String cloudflare
```

For a local ARM64 test, change the platform to `linux/arm64` (emulation may be slower).

## Upstream projects

- [Caddy](https://github.com/caddyserver/caddy)
- [xcaddy](https://github.com/caddyserver/xcaddy)
- [Cloudflare DNS module](https://github.com/caddy-dns/cloudflare)

Caddy and its modules retain their respective upstream licenses. This repository provides the Docker build recipe and publishing workflow.
