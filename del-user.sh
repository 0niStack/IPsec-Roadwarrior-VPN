#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
name=${1:?usage: del-user.sh name}
sed -i "/^${name}:/d" users.txt
./apply.sh
swanctl --terminate --ike rw-eap 2>/dev/null || true
