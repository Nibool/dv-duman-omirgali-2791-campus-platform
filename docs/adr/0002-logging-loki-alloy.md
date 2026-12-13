# 0002. Loki and Alloy for logs
Context: the variant requires loki-alloy.
Decision: Alloy reads pod logs through the Kubernetes API, Loki stores them for 7 days.
Why 7 days: enough to investigate recent incidents while fitting a 3 GiB volume.
Alternatives: CloudWatch with Fluent Bit (other variant), ELK (too heavy).
