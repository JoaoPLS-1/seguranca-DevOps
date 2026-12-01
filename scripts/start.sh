#!/bin/sh
set -eu
umask 077
mkdir -p /tmp/segdevops/tls

# Chave privada criada em runtime; nunca incorporada à imagem ou ao Git.
openssl req -x509 -newkey rsa:2048 -sha256 -nodes -days 7 \
    -subj '/CN=localhost' \
    -addext 'subjectAltName=DNS:localhost,IP:127.0.0.1' \
    -keyout /tmp/segdevops/tls/server.key \
    -out /tmp/segdevops/tls/server.crt 2>/dev/null
cat /tmp/segdevops/tls/server.crt /tmp/segdevops/tls/server.key > /tmp/segdevops/tls/server.pem

apache2 -t -f /opt/app/apache.conf
haproxy -c -f /opt/app/haproxy.cfg

apache_pid=''
proxy_pid=''
cleanup() {
    trap - EXIT TERM INT
    if [ -n "$proxy_pid" ]; then kill -TERM "$proxy_pid" 2>/dev/null || true; fi
    if [ -n "$apache_pid" ]; then kill -TERM "$apache_pid" 2>/dev/null || true; fi
    wait 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 0' TERM INT

apache2 -f /opt/app/apache.conf -DFOREGROUND &
apache_pid=$!
haproxy -W -db -f /opt/app/haproxy.cfg &
proxy_pid=$!

# Encerra o contêiner se algum dos dois serviços morrer.
while kill -0 "$apache_pid" 2>/dev/null && kill -0 "$proxy_pid" 2>/dev/null; do
    sleep 1 &
    wait $! || true
done
exit 1
