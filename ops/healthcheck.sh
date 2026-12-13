#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# usage: ops/healthcheck.sh <base-url>
[ $# -eq 1 ] || die "usage: $0 http://HOST"
for path in /healthz /readyz; do
  curl -fsS --max-time 5 "$1$path" || die "$path failed"
  echo
done
echo "HEALTHY"
