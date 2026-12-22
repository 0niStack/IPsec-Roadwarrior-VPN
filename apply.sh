#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
set -a; . ./config.env; set +a
envsubst '${SERVER_FQDN} ${LOCAL_TS} ${POOL} ${DNS}' < templates/rw.conf.tpl > /etc/swanctl/conf.d/rw.conf
{
  echo "secrets {"
  i=0
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    i=$((i+1))
    n=${line%%:*}
    p=${line#*:}
    printf '  eap-%s {\n    id = "%s"\n    secret = "%s"\n  }\n' "$i" "$n" "$p"
  done < users.txt
  echo "}"
} > /etc/swanctl/conf.d/eap-secrets.conf
chmod 600 /etc/swanctl/conf.d/eap-secrets.conf /etc/swanctl/conf.d/rw.conf
swanctl --load-all
