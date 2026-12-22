#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[ "$(id -u)" -eq 0 ] || { echo "run as root"; exit 1; }
set -a; . ./config.env; set +a

apt-get update -qq
apt-get install -y strongswan strongswan-swanctl strongswan-pki charon-systemd \
  libcharon-extra-plugins libcharon-extauth-plugins gettext-base openssl

install -d -m 700 "$CA_DIR"
if [ ! -f "$CA_DIR/ca.key" ]; then
  pki --gen --type rsa --size 4096 --outform pem > "$CA_DIR/ca.key"
  chmod 600 "$CA_DIR/ca.key"
  pki --self --ca --lifetime 3650 --in "$CA_DIR/ca.key" --type rsa --dn "CN=${CA_CN}" --outform pem > "$CA_DIR/ca.crt"
fi
cp "$CA_DIR/ca.crt" /etc/swanctl/x509ca/ca.crt

san=(--san "$SERVER_FQDN")
if [ -n "${SERVER_IP:-}" ]; then san+=(--san "$SERVER_IP"); fi
if [ ! -f /etc/swanctl/x509/server.crt ]; then
  pki --gen --type rsa --size 3072 --outform pem > /etc/swanctl/private/server.key
  chmod 600 /etc/swanctl/private/server.key
  pki --pub --in /etc/swanctl/private/server.key --type rsa \
    | pki --issue --lifetime 1825 --cacert "$CA_DIR/ca.crt" --cakey "$CA_DIR/ca.key" \
        --dn "CN=${SERVER_FQDN}" "${san[@]}" --flag serverAuth --flag ikeIntermediate --outform pem \
    > /etc/swanctl/x509/server.crt
fi

cat > /etc/sysctl.d/99-ipsec-rw.conf <<SYS
net.ipv4.ip_forward=1
net.ipv4.conf.all.accept_redirects=0
net.ipv4.conf.all.send_redirects=0
SYS
sysctl --system >/dev/null

if ufw status | grep -q "Status: active"; then
  ufw allow 500/udp
  ufw allow 4500/udp
  ufw route allow from "$POOL"
  ufw route allow to "$POOL"
  if [ "$NAT" = yes ] && ! grep -q "ipsec-rw" /etc/ufw/before.rules; then
    printf '# ipsec-rw\n*nat\n:POSTROUTING ACCEPT [0:0]\n-A POSTROUTING -s %s -o %s -j MASQUERADE\nCOMMIT\n\n' "$POOL" "$WAN_IF" \
      | cat - /etc/ufw/before.rules > /tmp/before.rules.new
    install -m 640 -o root -g root /tmp/before.rules.new /etc/ufw/before.rules
    rm -f /tmp/before.rules.new
  fi
  ufw reload
elif [ "$NAT" = yes ]; then
  iptables -t nat -C POSTROUTING -s "$POOL" -o "$WAN_IF" -j MASQUERADE 2>/dev/null \
    || iptables -t nat -A POSTROUTING -s "$POOL" -o "$WAN_IF" -j MASQUERADE
  echo "ufw inactive: masquerade rule is not persistent"
fi

touch users.txt
chmod 600 users.txt
systemctl enable --now strongswan
./apply.sh
echo "CA certificate for clients: $CA_DIR/ca.crt"
