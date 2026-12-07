# HostDown

**Meaning:** Prometheus cannot scrape node_exporter on the host for 2 minutes.

## Triage
1. `ping <host>` and `ssh <host>`: is the server itself down, or only the exporter?
2. If SSH works: `systemctl status node_exporter`, `journalctl -u node_exporter -n 50`.
3. Check host firewall: `firewall-cmd --list-ports` must include `9100/tcp` (from the Prometheus server only).
4. If the server is unreachable: check the hypervisor/Azure portal console, recent patching (`last reboot`), and power/network events.

## Resolve
- Exporter stopped → `systemctl enable --now node_exporter`.
- Server down → escalate to the infrastructure on-call; open an incident if production.

## After
Record the cause in the incident ticket. If it was a planned reboot, add a silence in Alertmanager next time.
