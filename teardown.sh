#!/usr/bin/env bash
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run as root"; exit 1; }
swanctl --terminate --ike rw-eap 2>/dev/null || true
swanctl --terminate --ike rw-cert 2>/dev/null || true
rm -f /etc/swanctl/conf.d/rw.conf /etc/swanctl/conf.d/eap-secrets.conf
rm -f /etc/sysctl.d/99-ipsec-rw.conf
swanctl --load-all
