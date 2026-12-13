#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# Dumps the database and uploads it to the backup bucket. usage: ops/backup.sh
[ $# -eq 0 ] || die "usage: $0"
file="campus-$(date -u +%Y%m%dT%H%M%SZ).sql.gz"
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
kubectl -n "$NS" exec "$P-mysql-0" -- sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot --single-transaction --set-gtid-purged=OFF --databases campus' | gzip > "$tmp"
aws s3 cp "$tmp" "s3://$P-backups-$(account)/$file"
echo "OK $file"
