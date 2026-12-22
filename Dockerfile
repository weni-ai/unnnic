FROM node:22.17.1-alpine3.22 AS builder

WORKDIR /home/app

COPY ./package.json ./package-lock.json ./.npmrc ./

RUN npm install

COPY . .

RUN npm run build-storybook

FROM ghcr.io/nginx/nginx-unprivileged:1-alpine

COPY --from=builder /home/app/storybook-static /usr/share/nginx/html/
