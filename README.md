# Observability Stack — Prometheus · Grafana · Alertmanager · Loki

![validate](https://github.com/sudhi4devops/observability-stack/actions/workflows/validate.yml/badge.svg)
![Prometheus](https://img.shields.io/badge/Prometheus-2.55-E6522C?logo=prometheus)
![Grafana](https://img.shields.io/badge/Grafana-11-F46800?logo=grafana)

A complete, self-hosted monitoring and alerting stack for a Linux server fleet and the applications on it,
started with one `docker compose up`. **Alert rules are unit-tested** with `promtool`, routing is tested with
`amtool`, and every alert links to a **runbook**.

## Architecture

```mermaid
flowchart LR
  subgraph Targets
    N[RHEL servers<br/>node_exporter :9100]
    C[containers<br/>cAdvisor]
    A[orders-api<br/>/metrics]
    U[public URLs]
  end
  N --> P[(Prometheus<br/>recording + alert rules)]
  C --> P
  A --> P
  BB[blackbox exporter] -->|probe| U
  BB --> P
  P --> AM[Alertmanager<br/>grouping · inhibition · routing]
  AM -->|warning| E1[email: platform team]
  AM -->|critical| E2[email + Teams: on-call]
  L[promtail] -->|syslog, container logs| LO[(Loki)]
  P --> G[Grafana<br/>provisioned dashboards]
  LO --> G
```

## What it shows

| Practice | Where |
|---|---|
| **Alerts as code with unit tests** (`promtool test rules`): fires when it should, stays quiet when it shouldn't | `prometheus/tests/` |
| **Recording rules** so dashboards and alerts share one definition of "CPU %" or "error ratio" | `prometheus/rules/recording.yml` |
| **Predictive alerting**: `predict_linear` warns 24h before a disk fills | `HostDiskWillFillIn24h` |
| **SLO-style app alerting** on RED metrics (rate, errors, duration) | `HighErrorRate`, `orders-api-red.json` |
| **Multi-window, multi-burn-rate SLO alerts** (Google SRE Workbook): 99.5% availability, fast burn pages, slow burn tickets | `prometheus/rules/slo-orders-api.yml` |
| Synthetic monitoring and **TLS expiry** checks | blackbox exporter, `SslCertificateExpiresSoon` |
| **Alert fatigue control**: grouping, severity routing, inhibition (HostDown silences its symptoms) | `alertmanager/alertmanager.yml` |
| **Runbook for every paging alert**, linked from the alert itself | `runbooks/` |
| **Dashboards as code**, provisioned read-only | `grafana/` |
| Central **log aggregation** for syslog and containers | Loki + promtail |
| File-based service discovery for servers from a CMDB/Satellite export | `prometheus/targets/` |
| No secrets in Git; config rendered from `.env` | `alertmanager/render.sh`, `.env.example` |

## Run it

```bash
cp .env.example .env              # set Grafana password, SMTP and Teams webhook
./alertmanager/render.sh
docker compose up -d
```

| Service | URL |
|---|---|
| Grafana | http://localhost:3000 (admin / your password) |
| Prometheus | http://localhost:9090 |
| Alertmanager | http://localhost:9093 |

## Test the alerts

```bash
cd prometheus/tests
promtool test rules node-alerts.test.yml service-alerts.test.yml slo-orders-api.test.yml
```

## Alerts

| Alert | Severity | Condition |
|---|---|---|
| HostDown | critical | node_exporter unreachable 2m |
| HostHighCpu / HostHighMemory | warning | > 90% for 15m / 10m |
| HostDiskWillFillIn24h | warning | linear prediction < 0 within 24h and < 20% free |
| HostDiskAlmostFull | critical | < 5% free |
| HostRebootRequired | info | reboot pending for 24h after patching |
| EndpointDown | critical | HTTP probe failing 3m |
| OrdersApiErrorBudgetFastBurn | critical | > 7.2% errors (14.4x budget burn) over 1h **and** 5m |
| OrdersApiErrorBudgetSlowBurn | warning | > 3% errors (6x budget burn) over 6h **and** 30m |
| SslCertificateExpiresSoon | warning | certificate expires in < 14 days |
| HighErrorRate | critical | > 5% HTTP 5xx over 5m |
| ContainerRestarting | warning | > 3 restarts in 15m |

## License

MIT
