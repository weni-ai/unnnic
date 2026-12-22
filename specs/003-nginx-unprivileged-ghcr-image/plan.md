# Implementation Plan: Storybook image base moved to ghcr.io nginx-unprivileged

**Branch**: `feature/nginx-unprivileged-ghcr-image` | **Date**: 2026-12-21 | **Spec**: [spec.md](spec.md)

**Input**: Engineering specification from `/specs/003-nginx-unprivileged-ghcr-image/spec.md`

## Inherited Context

- Product Spec: none (engineering origin, see `## Origin Without Product Spec` in the spec)
- Pinned version: not applicable
- Architecture doc: none
- Engineering Spec: `specs/003-nginx-unprivileged-ghcr-image/spec.md`

## Summary

Change the `FROM` of the final stage of `Dockerfile` from `nginxinc/nginx-unprivileged:1` to `ghcr.io/nginx/nginx-unprivileged:1-alpine` and verify that the resulting image serves Storybook on port 8080 as user 101. Research shows both images are runtime-compatible ([research.md](research.md)).

## Technical Context

**Language/Version**: Dockerfile (builder stage: `node:22.17.1-alpine3.22`, unchanged)

**Primary Dependencies**: `ghcr.io/nginx/nginx-unprivileged:1-alpine`

**Storage**: N/A

**Testing**: `docker build` + `docker run` smoke test (HTTP 200 on port 8080); `grep` checks

**Target Platform**: Linux container (Kubernetes deployment via `weni-ai/kubernetes-manifests`)

**Project Type**: Vue 3 component library with a Storybook deployment image

**Performance Goals**: none; static file serving

**Constraints**: keep port 8080 and non-root user 101

**Scale/Scope**: one line in one file

## Constitution Check

| Gate | Result |
|------|--------|
| II. Security and Secrets (non-root, no secrets) | Pass |
| V. Specification Traceability (origin section present) | Pass |
| VIII. Changelog (not user-facing for library consumers) | Pass, no entry needed |
| Others (components, styling, a11y, i18n, tests) | Not touched |

Re-check after design: no change.

## Project Structure

### Documentation (this feature)

```text
specs/003-nginx-unprivileged-ghcr-image/
├── plan.md
├── research.md
├── quickstart.md
├── spec.md
├── checklists/requirements.md
└── tasks.md
```

### Source Code (repository root)

```text
Dockerfile   # final stage FROM line changes
```

**Structure Decision**: single-file change; no data model or contracts are needed.

## Delivery Sequence

1. Edit `Dockerfile` — the only code change.
2. Build and smoke test the image locally — proves acceptance criteria 2 to 4.

**Cross-repository coordination**: none.

## Peak Load Plan

- Declared peak: not applicable (static Storybook site, unchanged traffic profile).

## Observability Plan

- No logging change. The nginx access/error logs go to stdout/stderr as before.

## Rollout and Rollback Plan

- Rollout: direct deploy through the existing tag workflow.
- Backward compatibility window: same port and user, so the manifests need no change.
- Rollback: revert the line and re-tag.
- Migration reversibility: not applicable.
