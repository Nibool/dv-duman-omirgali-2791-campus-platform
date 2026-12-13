# 0005. One public node, database only inside the cluster
Decision: the node is in the public subnet with only port 80 open; MySQL is a headless ClusterIP service.
A private subnet exists without an internet route.
Alternatives: private node with NAT gateway and load balancer (cost).
Consequences: the database pod runs on a node in the public subnet, protected by the security group and cluster network.
