# OrdersApiErrorBudgetFastBurn / OrdersApiErrorBudgetSlowBurn

**SLO:** 99.5% of orders-api requests succeed (non-5xx) over a rolling 30 days. Error budget = 0.5% of requests.

| Alert | Burn rate | Windows | Budget used | Severity |
|---|---|---|---|---|
| OrdersApiErrorBudgetFastBurn | 14.4x (> 7.2% errors) | 1h **and** 5m | 2% in 1 hour | critical: page |
| OrdersApiErrorBudgetSlowBurn | 6x (> 3% errors) | 6h **and** 30m | 5% in 6 hours | warning: ticket |

**Meaning:** customers are seeing failures fast enough that, if nothing changes, the month's error budget runs out
in about 2 days (fast) or 5 days (slow). The short window means the problem is still happening right now.

## Triage
1. Grafana → *orders-api — RED metrics*: which endpoint is failing, and when did it start?
2. Did a deployment just happen? Check Argo CD history for the application.
3. Loki: `{job="docker", container="orders-api"} |= "ERROR"`.
4. Check dependencies (database, Key Vault, downstream APIs) for errors or saturation.

## Resolve
- Bad release → roll back first, investigate after (Argo CD: sync to the previous revision).
- Dependency failure → fail over or scale the dependency; consider shedding non-critical traffic.
- Slow burn with no clear cause → open a ticket, review in the next working day, and track budget left.

## After
- If more than 25% of the budget was spent in one incident, write a short postmortem.
