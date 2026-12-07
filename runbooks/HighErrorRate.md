# HighErrorRate

**Meaning:** More than 5% of requests to the service returned HTTP 5xx over 5 minutes.

## Triage
1. Grafana → *orders-api — RED metrics*: which path is failing, and did latency rise first?
2. Loki: `{job="docker", container="orders-api"} |= "ERROR"`.
3. Did a deployment just happen? Check Argo CD history for the application.

## Resolve
- Bad release → roll back (Argo CD: sync to the previous revision, or revert the image tag commit).
- Dependency failure → check database/Key Vault connectivity, then fail over or scale.
