# FreeCut web app.
#
# Multi-stage build: Vite static bundle (dist/) served by nginx.
#
# The downloader base URL is baked at build time via
# VITE_TELEGRAM_DOWNLOADER_URL (e.g. /freecut-server on a same-origin host
# reverse proxy).

FROM node:24-bookworm AS build

WORKDIR /app

ARG VITE_TELEGRAM_DOWNLOADER_URL

COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts

COPY . .
RUN npm run build

FROM nginx:1.27-alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf

COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
