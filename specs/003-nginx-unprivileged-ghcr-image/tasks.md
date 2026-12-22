# Tasks: Storybook image base moved to ghcr.io nginx-unprivileged

**Input**: Design documents from `/specs/003-nginx-unprivileged-ghcr-image/`

**Prerequisites**: plan.md, spec.md, research.md

## Phase 1: Implementation

- [x] T001 Replace `FROM nginxinc/nginx-unprivileged:1` with `FROM ghcr.io/nginx/nginx-unprivileged:1-alpine` in the final stage of `Dockerfile`

## Phase 2: Verification

- [x] T002 Confirm no remaining references to `nginxinc/nginx-unprivileged` outside `specs/` (`grep -rn nginxinc --exclude-dir=node_modules --exclude-dir=.git .`)
- [x] T003 Build the image with `docker build -t unnnic-storybook:test .` and confirm `User=101` and port 8080 with `docker image inspect`
- [x] T004 Run the container and confirm `http://localhost:8080/` returns HTTP 200 (see `specs/003-nginx-unprivileged-ghcr-image/quickstart.md`)
- [x] T005 Confirm `git diff --stat` touches only `Dockerfile` and `specs/003-nginx-unprivileged-ghcr-image/`

## Dependencies

T001 first; T002 to T005 after T001 (T003 before T004).
