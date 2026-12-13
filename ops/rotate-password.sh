#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# Rotates the app_rw password without downtime (MySQL dual passwords).
new="$(openssl rand -hex 12)Aa_9"
echo "ALTER USER 'app_rw'@'%' IDENTIFIED BY '$new' RETAIN CURRENT PASSWORD" | mysql_root
json=$(aws secretsmanager get-secret-value --secret-id "$P/app" --query SecretString --output text | jq -c --arg p "$new" '.app_rw_password=$p')
aws secretsmanager put-secret-value --secret-id "$P/app" --secret-string "$json" >/dev/null
"$(dirname "$0")/sync-secrets.sh"
kubectl -n "$NS" rollout restart "deployment/$P-app"
kubectl -n "$NS" rollout status "deployment/$P-app"
echo "ALTER USER 'app_rw'@'%' DISCARD OLD PASSWORD" | mysql_root
echo "Rotated app_rw password"
