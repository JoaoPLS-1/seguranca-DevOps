FROM docker.io/library/ubuntu:24.04

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
       apache2 haproxy openssl ca-certificates curl sqlite3 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 app \
    && useradd --uid 10001 --gid app --no-create-home --shell /usr/sbin/nologin app \
    && mkdir -p /opt/app /tmp/segdevops/tls \
    && chown -R app:app /tmp/segdevops

COPY app/index.html /var/www/html/index.html
COPY config/apache.conf /opt/app/apache.conf
COPY config/haproxy.cfg /opt/app/haproxy.cfg
COPY scripts/start.sh /opt/app/start.sh
RUN chmod 0555 /opt/app/start.sh

USER 10001:10001
EXPOSE 8080 8443
HEALTHCHECK --interval=15s --timeout=5s --start-period=15s --retries=3 \
    CMD curl --fail --silent --insecure https://127.0.0.1:8443/ > /dev/null || exit 1
ENTRYPOINT ["/opt/app/start.sh"]
