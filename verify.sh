#!/usr/bin/env bash
set -euo pipefail
swanctl --list-conns
swanctl --list-sas
swanctl --list-pools
journalctl -u strongswan -n 30 --no-pager
