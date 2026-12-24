FROM pandoc/minimal:3.14@sha256:652137d4297489195e767ab364849c905932de5e4e1a65442b94cede6bf7603e AS pandoc_bin

FROM python:3.15.3-alpine3.25@sha256:13776e2caf0d34b5e76aedb7cec8682d4912b694e2cfda15ec7391124c1d211b

RUN apk update \
    && apk upgrade --no-cache \
    && rm -rf /var/cache/apk/* \
    && pip uninstall -y pip \
    && rm -rf /usr/local/lib/python3.13/ensurepip /root/.cache \
    && addgroup -g 1001 docs \
    && adduser -u 1001 -D -G docs -h /home/docs -s /sbin/nologin docs \
    && mkdir -p /output /workspace \
    && chown -R 1001:1001 /output \
    && chmod 0755 /output

COPY --from=pandoc_bin /usr/local/bin/pandoc /usr/local/bin/pandoc
COPY publish-docs.sh /usr/local/bin/publish-docs

RUN sed -i 's/\r$//' /usr/local/bin/publish-docs \
    && chmod 0755 /usr/local/bin/publish-docs \
    && python3 --version \
    && pandoc --version | head -n 2

USER docs
WORKDIR /workspace

ENTRYPOINT ["/usr/local/bin/publish-docs"]
