#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
set -a; . ./config.env; set +a
name=${1:?usage: add-client-cert.sh name}
d="$CA_DIR/clients/$name"
install -d -m 700 "$d"
pki --gen --type rsa --size 3072 --outform pem > "$d/$name.key"
pki --pub --in "$d/$name.key" --type rsa \
  | pki --issue --lifetime 730 --cacert "$CA_DIR/ca.crt" --cakey "$CA_DIR/ca.key" \
      --dn "CN=$name" --san "$name" --flag clientAuth --outform pem \
  > "$d/$name.crt"
pw=$(openssl rand -hex 8)
openssl pkcs12 -export -inkey "$d/$name.key" -in "$d/$name.crt" -certfile "$CA_DIR/ca.crt" \
  -name "$name" -keypbe PBE-SHA1-3DES -certpbe PBE-SHA1-3DES -macalg sha1 \
  -passout "pass:$pw" -out "$d/$name.p12"
echo "file: $d/$name.p12"
echo "p12 password: $pw"
