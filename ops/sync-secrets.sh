#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# Copies the secret from Secrets Manager into a Kubernetes Secret.
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
aws secretsmanager get-secret-value --secret-id "$P/app" --query SecretString --output text |
  jq -r 'to_entries[] | "\(.key)=\(.value)"' > "$tmp" || die "cannot read secret $P/app"
kubectl -n "$NS" create secret generic "$P-secrets" --from-env-file="$tmp" --dry-run=client -o yaml | kubectl apply -f -
