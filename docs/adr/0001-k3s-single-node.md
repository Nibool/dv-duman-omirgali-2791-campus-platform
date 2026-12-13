# 0001. k3s on one EC2 VM
Context: the variant requires k3s-1-node; Learner Lab credits are limited.
Decision: k3s on one t3.large, provisioned by Terraform and user data.
Alternatives: EKS (control plane cost), kubeadm (more manual work).
Consequences: no node redundancy; a second node would need a join token.
