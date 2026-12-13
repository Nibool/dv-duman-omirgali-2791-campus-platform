#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# Generates all passwords once and stores them in AWS Secrets Manager.
if aws secretsmanager get-secret-value --secret-id "$P/app" >/dev/null 2>&1; then
  echo "Secret already has a value, nothing to do"; exit 0
fi
pw() { echo "$(openssl rand -hex 12)Aa_9"; }
json=$(printf '{"mysql_root_password":"%s","admin_password":"%s","app_rw_password":"%s","app_ro_password":"%s","exporter_password":"%s","grafana_password":"%s","secret_key":"%s"}' \
  "$(pw)" "$(pw)" "$(pw)" "$(pw)" "$(pw)" "$(pw)" "$(openssl rand -hex 32)")
aws secretsmanager put-secret-value --secret-id "$P/app" --secret-string "$json" >/dev/null
echo "Secrets stored in $P/app"
