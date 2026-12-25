# Stage 1: build the static export (next.config.ts: output "export" -> out/)
# The result is static files, the same for every CPU, so build once on the
# build machine's own platform
FROM --platform=$BUILDPLATFORM node:24-alpine AS build
WORKDIR /app

# Dependencies first: this layer is cached until package*.json changes
COPY package.json package-lock.json ./
# HUSKY=0: skip installing git hooks (no .git inside the image)
ENV HUSKY=0 NEXT_TELEMETRY_DISABLED=1
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

# Stage 2: only the static files, served by nginx as a non-root user
FROM nginxinc/nginx-unprivileged:1.30-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/out /usr/share/nginx/html
EXPOSE 3000
