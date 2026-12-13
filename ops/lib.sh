# shellcheck shell=bash
# shared settings for ops scripts
P=dv-duman-omirgali-2791
NS=$P
REGION=${AWS_DEFAULT_REGION:-us-east-1}
export AWS_DEFAULT_REGION=$REGION
[ -f "$HOME/.kube/config" ] && export KUBECONFIG=${KUBECONFIG:-$HOME/.kube/config}
account() { aws sts get-caller-identity --query Account --output text; }
die() { echo "ERROR: $*" >&2; exit 1; }
# run SQL as MySQL root; SQL comes from stdin
mysql_root() { kubectl -n "$NS" exec -i "$P-mysql-0" -- sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot "$@"' sh "$@"; }
secret_value() { kubectl -n "$NS" get secret "$P-secrets" -o "jsonpath={.data.$1}" | base64 -d; }
