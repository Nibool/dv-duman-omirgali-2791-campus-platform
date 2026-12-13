# Hackathon Teams (campus-platform)

A FastAPI service for hackathon teams, run on k3s in AWS. Variant prefix `dv-duman-omirgali-2791`.

```mermaid
flowchart LR
  U[Users] -->|HTTP 80| I[Traefik ingress]
  subgraph VPC 10.48.0.0/16 public subnet: EC2 with k3s
    I --> A[app pods x2-5] --> D[(MySQL StatefulSet)]
    I --> G[Grafana]
    P[Prometheus] --> A
    AL[Alloy] --> L[Loki]
  end
  GH[GitHub Actions self-hosted runner] --> R[ECR] --> A
  SM[Secrets Manager] --> A
  D -->|cron backup| S[S3 backups]
  A --> F[S3 files]
```

## Deploy from zero
1. `cd terraform`, copy `terraform.tfvars.example` to `terraform.tfvars`, then `terraform init && terraform apply`.
2. `ops/set-secrets.sh`
3. Connect to the VM with SSM Session Manager and register a GitHub self-hosted runner as user `ubuntu`.
4. Run the `cd` workflow.

## Roll back
Actions, `rollback`, Run workflow, enter a previous image tag.

## When the app is down
- `curl -i http://HOST/readyz`
- `kubectl -n dv-duman-omirgali-2791 get pods`
- `kubectl -n dv-duman-omirgali-2791 describe pod POD`
- `kubectl -n dv-duman-omirgali-2791 logs deploy/dv-duman-omirgali-2791-app --tail=50`
- `ss -tlnp`, `journalctl -u k3s -n 50`

## Links
- Dashboard: `http://184.197.75.241/grafana`
- Demo video: https://youtu.be/q60o1P7dgkM?si=WTsBQXjtqN6sBQGt
- Decisions: [docs/adr](docs/adr)

## Cost
TODO: https://calculator.aws/#/estimate?id=9918e52dac2eed4fccf1a45093e187306ada9243
