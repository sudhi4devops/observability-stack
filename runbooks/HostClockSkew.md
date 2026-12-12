# HostClockSkew

**Meaning:** The server's clock has been more than 50 ms away from its NTP source for 10 minutes
(`node_timex_offset_seconds`). TLS handshakes, Kerberos tickets (5 minute limit), log correlation and audit
trails all depend on correct time, and time synchronisation is an audit control (PCI DSS v4.0 req. 10.6).

## Triage
1. Is chrony running and synchronised? `systemctl status chronyd`, `chronyc tracking` (look at *System time*
   and *Leap status*).
2. Can it reach its sources? `chronyc sources -v`: `^*` marks the selected source, `?` means unreachable.
3. Is UDP 123 blocked? `chronyc activity`, then check the host and network firewalls towards the NTP servers.
4. Is it only this host or several? Many hosts drifting at once points at the internal NTP server itself.
5. VMs: check for a recent live migration, snapshot restore or host time sync fighting chrony.

## Resolve
- Source unreachable → fix the firewall/route, or point `/etc/chrony.conf` at a reachable internal source and
  `systemctl restart chronyd`.
- Large offset that chrony is slewing slowly → `chronyc makestep` to step the clock now (applications sensitive to
  time jumps, such as databases, may need a restart afterwards).
- Hypervisor sync conflicting with chrony → disable one of them (keep chrony).
- Confirm the alert clears: `chronyc tracking` shows *System time* well under 0.05 s.
