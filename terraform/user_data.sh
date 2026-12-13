#!/bin/bash
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y git curl unzip jq docker.io cron apache2-utils

curl -fsSL https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o /tmp/aws.zip
unzip -q /tmp/aws.zip -d /tmp && /tmp/aws/install

curl -sfL https://get.k3s.io | INSTALL_K3S_CHANNEL=stable sh -

usermod -aG docker ubuntu
install -d -o ubuntu -g ubuntu /home/ubuntu/.kube
install -o ubuntu -g ubuntu -m 600 /etc/rancher/k3s/k3s.yaml /home/ubuntu/.kube/config
cat >> /etc/environment <<EOF
KUBECONFIG=/home/ubuntu/.kube/config
AWS_DEFAULT_REGION=${region}
APP_OWNER="${app_owner}"
EOF

git clone https://github.com/${repo}.git /opt/campus
chown -R ubuntu:ubuntu /opt/campus

# variant: backup_cron_utc (the VM clock is UTC)
cat > /etc/cron.d/dv-duman-omirgali-2791 <<'EOF'
KUBECONFIG=/home/ubuntu/.kube/config
AWS_DEFAULT_REGION=${region}
PATH=/usr/local/bin:/usr/bin:/bin
37 3 * * * ubuntu /opt/campus/ops/backup.sh >> /home/ubuntu/backup.log 2>&1
17 */6 * * * ubuntu /opt/campus/ops/ecr-login.sh >> /home/ubuntu/ecr.log 2>&1
@reboot ubuntu sleep 120 && /opt/campus/ops/ecr-login.sh >> /home/ubuntu/ecr.log 2>&1
EOF
