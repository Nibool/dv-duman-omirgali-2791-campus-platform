#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# usage: ops/restore.sh [backup-file-name]   (default: latest)
[ $# -le 1 ] || die "usage: $0 [backup-file-name]"
bucket="$P-backups-$(account)"
file=${1:-$(aws s3 ls "s3://$bucket/" | awk '{print $4}' | sort | tail -n 1)}
[ -n "$file" ] || die "no backups in $bucket"
aws s3 cp "s3://$bucket/$file" - | gunzip | mysql_root
echo "Restored $file"
