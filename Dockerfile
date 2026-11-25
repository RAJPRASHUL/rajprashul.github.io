FROM node:22-bookworm-slim AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci
COPY index.html vite.config.ts ./
COPY src/ ./src/
RUN npm run build && printf 'ok\n' > dist/health

FROM busybox:1.37
WORKDIR /site
COPY --from=build /app/dist/ ./
USER 65534:65534
ENV PORT=8000
EXPOSE 8000
CMD ["sh", "-c", "exec httpd -f -p 0.0.0.0:${PORT} -h /site"]
