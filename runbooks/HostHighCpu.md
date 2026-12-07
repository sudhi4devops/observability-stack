# HostHighCpu

**Meaning:** Average CPU usage has been above 90% for 15 minutes.

## Triage
1. `top -o %CPU` or `pidstat 5 3`: which process is responsible?
2. Was there a recent deployment or cron job? `journalctl --since "-30 min"`.
3. Check load vs cores: `uptime`, `nproc`.

## Resolve
- Runaway process → restart the service gracefully; capture `perf top`/thread dump first if it is an app.
- Legitimate load growth → scale out or resize; open a capacity ticket.
