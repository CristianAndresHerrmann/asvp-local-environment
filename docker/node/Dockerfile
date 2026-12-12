FROM node:26.14.0-trixie-slim@sha256:0266f6c9d930c7e62881a56f737231ea23fc02b0e96703da0784a09032f71389

ARG NPM_VERSION=11.21.3

ENV NODE_ENV=development

WORKDIR /app

RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/* \
    && CURRENT_NPM="$(npm -v)" \
    && if [ "${CURRENT_NPM}" != "${NPM_VERSION}" ]; then \
        npm install -g "npm@${NPM_VERSION}" \
        && npm cache clean --force; \
    fi

COPY vite-entrypoint.sh /usr/local/bin/vite-entrypoint
RUN sed -i 's/\r$//' /usr/local/bin/vite-entrypoint && chmod 0755 /usr/local/bin/vite-entrypoint

RUN mkdir -p /app/node_modules /app/dist/build /shared/runtime \
    && chown -R node:node /app /shared

USER node
EXPOSE 5173
