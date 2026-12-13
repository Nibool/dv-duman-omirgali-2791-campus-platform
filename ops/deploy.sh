#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"
# usage: ops/deploy.sh <image-tag>
[ $# -eq 1 ] || die "usage: $0 <image-tag>"
TAG=$1
cd "$(dirname "$0")/.."
ACC=$(account)
IMAGE="$ACC.dkr.ecr.$REGION.amazonaws.com/$P-app:$TAG"
render() {
  sed -e "s|__IMAGE__|$IMAGE|g" -e "s|__TAG__|$TAG|g" -e "s|__BUCKET__|$P-files-$ACC|g" \
      -e "s|__OWNER__|${APP_OWNER:-Omirgali Duman}|g" "$1" | kubectl apply -f -
}
kubectl apply -f k8s/namespace.yaml
ops/sync-secrets.sh
ops/ecr-login.sh
render k8s/mysql.yaml
kubectl -n "$NS" rollout status "statefulset/$P-mysql" --timeout=400s
ops/init-db.sh
render k8s/app.yaml
kubectl -n "$NS" rollout status "deployment/$P-app" --timeout=300s
render k8s/monitoring.yaml
render k8s/logging.yaml
kubectl -n "$NS" create configmap "$P-dashboards" --from-file=k8s/dashboards/ --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$NS" rollout status "deployment/$P-grafana" --timeout=300s
echo "Deployed $IMAGE"
