FROM --platform=$BUILDPLATFORM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
ARG SITE_URL=https://slick.ge
ENV SITE_URL=$SITE_URL ASTRO_TELEMETRY_DISABLED=1
RUN npm run check && npm run build

FROM nginxinc/nginx-unprivileged:stable-alpine AS runtime
COPY docker/default.conf /etc/nginx/conf.d/default.conf
COPY docker/security-headers.conf /etc/nginx/security-headers.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
USER 101
ENTRYPOINT ["nginx", "-g", "daemon off;"]
