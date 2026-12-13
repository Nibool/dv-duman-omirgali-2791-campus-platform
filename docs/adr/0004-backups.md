# 0004. Logical backups to S3
Decision: mysqldump via cron on the VM at 03:37 UTC, stored in S3, expired after 14 days by a lifecycle rule.
Alternatives: EBS snapshots (not portable), Kubernetes CronJob (needs a custom image with aws cli).
Consequences: up to 24 hours of data can be lost; the VM must be running at that time.
