# EndpointDown

**Meaning:** The blackbox HTTP probe has failed for 3 minutes.

## Triage
1. `curl -v <url>` from the monitoring host and from outside the network.
2. Check `probe_http_status_code`, `probe_dns_lookup_time_seconds` and `probe_ssl_earliest_cert_expiry` in Prometheus to see whether it is DNS, TLS or the app.
3. Check the load balancer / App Service health and the app logs in Loki: `{job="docker"} |= "ERROR"`.

## Resolve
Restart or roll back the last deployment; if DNS/TLS, fix the record or renew the certificate.
