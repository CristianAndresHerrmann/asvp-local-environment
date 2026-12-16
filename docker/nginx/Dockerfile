FROM nginxinc/nginx-unprivileged:alpine-slim@sha256:a8cb0f33d51fa107c96fd2bd3a71aaf564ec131e9d2bdf8700944f0ed8b170d7

USER root

RUN apk update \
    && apk upgrade --no-cache \
    && rm -rf /var/cache/apk/* \
    && mkdir -p /usr/share/nginx/docs \
    && chown -R 1001:1001 /usr/share/nginx/docs \
    && chmod 0755 /usr/share/nginx/docs

USER nginx
