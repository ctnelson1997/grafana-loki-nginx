#!/bin/bash
set -e

if [ -z "$LOKI_AUTH_USER" ] || [ -z "$LOKI_AUTH_PASSWORD" ]; then
  echo "LOKI_AUTH_USER and LOKI_AUTH_PASSWORD must be set"
  exit 1
fi

htpasswd -bc /etc/nginx/.htpasswd "$LOKI_AUTH_USER" "$LOKI_AUTH_PASSWORD"

# Start Loki in the background
/loki-bin -config.file=/etc/loki/local-config.yaml &

nginx -g "daemon off;"