# 0003. Secrets Manager with a sync script
Decision: values live in AWS Secrets Manager; ops/sync-secrets.sh creates a Kubernetes Secret; the app reads files.
Alternatives: External Secrets Operator (one more component), values in CI secrets (copies of secrets).
Consequences: rotation needs a sync and a restart (ops/rotate-password.sh).
