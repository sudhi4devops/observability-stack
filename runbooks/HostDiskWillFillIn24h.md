# HostDiskWillFillIn24h

**Meaning:** At the current growth rate the filesystem will be full within 24 hours and is already below 20% free.

## Triage
1. `df -h <mountpoint>` and `du -xh --max-depth=2 <mountpoint> | sort -h | tail`.
2. Common culprits: `/var/log` (rotation broken), `/var/lib/docker`, old kernels in `/boot`, core dumps.

## Resolve
- Logs: fix logrotate, `journalctl --vacuum-time=7d`.
- Packages: `dnf remove --oldinstallonly --setopt installonly_limit=2 kernel`.
- Real growth: extend the LV — `lvextend -r -L +10G /dev/<vg>/<lv>`.
