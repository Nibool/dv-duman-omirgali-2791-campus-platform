#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# ECR tokens live 12 hours, so the pull secret is refreshed by cron.
reg="$(account).dkr.ecr.$REGION.amazonaws.com"
kubectl -n "$NS" create secret docker-registry "$P-ecr" --docker-server="$reg" --docker-username=AWS \
  --docker-password="$(aws ecr get-login-password)" --dry-run=client -o yaml | kubectl apply -f -
