#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
name=${1:?usage: add-user.sh name [password]}
pass=${2:-$(openssl rand -hex 12)}
if grep -q "^${name}:" users.txt; then echo "user exists"; exit 1; fi
echo "${name}:${pass}" >> users.txt
./apply.sh
echo "user: ${name}"
echo "password: ${pass}"
