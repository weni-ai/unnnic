# Engineering Specification: Storybook image base moved to ghcr.io nginx-unprivileged

**Repository**: unnnic (`@weni/unnnic-system`) — frontend

**Feature Branch**: `feature/nginx-unprivileged-ghcr-image`

**Created**: 2026-12-21

**Status**: Draft

## Origin Without Product Spec

- Product Spec: none
- Problem: The Storybook image built from `Dockerfile` serves its static files from `nginxinc/nginx-unprivileged:1`, a Docker Hub image published by a third-party organization that is no longer the upstream source. The upstream project now publishes the same unprivileged image at `ghcr.io/nginx/nginx-unprivileged`, and the floating `1` tag gives no control over the base operating system layer.
- Acceptance criteria: (1) The final stage of `Dockerfile` is `FROM ghcr.io/nginx/nginx-unprivileged:1-alpine`. (2) The image still builds and serves the Storybook static files from `/usr/share/nginx/html/` on port 8080 as the non-root user 101. (3) No other file references the old image name. (4) The library package (`@weni/unnnic-system`) is unchanged.

## Scope in This Repository

**This repository implements**:

- Replacing the runtime base image reference in the final stage of `Dockerfile`.

**Out of scope here**:

- The builder stage (`node:22.17.1-alpine3.22`), which is unchanged.
- The reusable build workflow `weni-ai/actions-workflows` and the deployment manifests in `weni-ai/kubernetes-manifests`, which consume the image by port and do not reference the base image.
- Pinning the base image by digest; see [Implementation Decisions](#implementation-decisions).

**Depends on**: Network access from the CI runners to `ghcr.io` to pull the base image (public image, no credentials needed).

## Current State

- `Dockerfile` — two stages: `builder` (`node:22.17.1-alpine3.22`, runs `npm run build-storybook`) and a final stage `FROM nginxinc/nginx-unprivileged:1` that copies `/home/app/storybook-static` to `/usr/share/nginx/html/`.
- `.github/workflows/build-unnnic-push-tag-shared.yaml` — builds `Dockerfile` through `weni-ai/actions-workflows` and updates `weni-ai/kubernetes-manifests`; it does not mention the base image.
- No other file in the repository references `nginx-unprivileged`.

## Technical Approach

### Components Affected

| Component | Change | Why |
|-----------|--------|-----|
| `Dockerfile` (final stage) | modified | Point `FROM` to `ghcr.io/nginx/nginx-unprivileged:1-alpine`. |

### Flow

CI builds `Dockerfile`: the `builder` stage produces `storybook-static`, and the final stage copies it into the nginx document root of the new base image. The new image keeps the same entrypoint, `USER 101`, document root and exposed port (8080) as the previous one (verified by inspecting both images), so the deployment needs no change.

### Rejected Alternatives

- Keep `nginxinc/nginx-unprivileged:1`: it stays on Docker Hub under the old organization and does not control the base operating system variant.
- Use the Debian variant (`1` or `1-bookworm`): larger image and larger attack surface than Alpine, with no feature needed by a static file server.

## Non-Functional Requirements

### Security and Authorization

The base image runs as the non-root user 101, unchanged. The Alpine variant reduces the package surface. No secrets are involved; the image is pulled anonymously from a public registry.

### Failure Handling

If `ghcr.io` is unreachable the build fails before any push, leaving the currently deployed image untouched.

## Test Strategy

| Acceptance criterion | How this repository proves it |
|----------------------|-------------------------------|
| (1) `FROM` uses the new image | `grep -n '^FROM' Dockerfile` shows `ghcr.io/nginx/nginx-unprivileged:1-alpine` in the final stage. |
| (2) Image builds and serves Storybook on 8080 as user 101 | `docker build` the image, run it, and request `http://localhost:8080/` expecting HTTP 200; `docker image inspect` shows `User=101` and port 8080. |
| (3) No leftover references | `grep -rn 'nginxinc' --exclude-dir=node_modules --exclude-dir=.git .` returns nothing outside `specs/`. |
| (4) Package unchanged | `git diff --stat` touches only `Dockerfile` and `specs/`. |

**Failure paths covered**: the base image tag is resolved with `docker manifest inspect` before the build, so a wrong tag fails early.

## Rollout and Rollback

Direct deploy through the existing tag-triggered workflow. Rollback is reverting the single-line change and re-tagging; the previous image keeps the same port and user, so nothing else needs to move.

## Constitution Alignment

| Principle | How this spec complies | Exception + justification |
|-----------|------------------------|---------------------------|
| II. Security and Secrets | Non-root runtime kept, no secrets added, smaller Alpine base. | none |
| V. Specification Traceability | Opens with the origin section required for engineering-born changes. | none |
| VII. Commit Messages | Commit follows the repository template. | none |
| VIII. Changelog Maintenance | The change is not user-facing for library consumers (no public interface or component behavior changes), so no entry is added. | none |

## Implementation Decisions

- **Tag `1-alpine`**: follows the major `1` line like the previous `1` tag, but selects Alpine as requested.
- **No digest pin**: the previous reference was not pinned either, and the request names the tag explicitly. Pinning can be a follow-up with automated updates.

## Clarifications

### Session 2026-12-21

- Clarify scan found no ambiguity that changes the approach; verified with `docker image inspect` that both images share `User=101` and exposed port 8080, and that `ghcr.io/nginx/nginx-unprivileged:1-alpine` resolves with `docker manifest inspect`.
