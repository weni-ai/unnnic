# Research: Storybook image base moved to ghcr.io nginx-unprivileged

## Decision: use `ghcr.io/nginx/nginx-unprivileged:1-alpine`

- **Rationale**: it is the image requested, published by the upstream nginx project. `docker manifest inspect` resolves the tag.
- **Alternatives considered**: `nginxinc/nginx-unprivileged:1` (current, Docker Hub, old organization); Debian-based `1` tag (larger, no benefit for static files).

## Compatibility check (`docker image inspect`)

| Property | `nginxinc/nginx-unprivileged:1` | `ghcr.io/nginx/nginx-unprivileged:1-alpine` |
|----------|-------------------------------|---------------------------------------------|
| User | 101 | 101 |
| Exposed port | 8080 | 8080 |
| Cmd | `nginx -g daemon off;` | `nginx -g daemon off;` |
| Entrypoint | none | `/docker-entrypoint.sh` (standard nginx entrypoint) |

The document root `/usr/share/nginx/html/` is the standard nginx location in both images, so the `COPY` instruction is unchanged.
