# Proxmox host

Scripts, config and scheduled jobs on the Proxmox VE host (`batcave`).

## Scripts

| Script | Installed as | Purpose |
| :--- | :--- | :--- |
| [update-lxcs.sh](scripts/update-lxcs.sh) | `/usr/local/bin/` | Updates all LXC containers via their native package manager (from [community-scripts/ProxmoxVE](https://github.com/community-scripts/ProxmoxVE), MIT) |
| [backup-host-config.sh](scripts/backup-host-config.sh) | `/usr/local/sbin/` | Tars up host config (`/etc/pve`, network, storage, cron, systemd units, local scripts, ssh, apt sources) plus package/disk state to the TrueNAS NFS share, keeps last 8 |
| [pve-remove-nag.sh](scripts/pve-remove-nag.sh) | `/usr/local/bin/` | Removes the subscription nag from the web and mobile UI |
| [pct-fstrim.sh](scripts/pct-fstrim.sh) | `/usr/local/sbin/` | Runs `pct fstrim` on all running LXC containers so deleted blocks return to the thin pool and SSD (the host `fstrim.timer` only covers host filesystems) |
| [truenas-watchdog.sh](scripts/truenas-watchdog.sh) | `/usr/local/sbin/` | Pings the TrueNAS VM every minute; after 4 min unreachable it force-restarts VM 101 (bounded timeouts, SIGKILL fallback, 30 min cooldown) |
| [app-update](scripts/app-update) | `/usr/local/sbin/` | Weekly update of the apps themselves, one at a time: saves data, updates, checks health and rolls back on failure. New major versions are only reported. See [automation](../docs/automation.md) |
| [gluetun-watchdog](scripts/gluetun-watchdog) | `/usr/local/sbin/` | Repairs the torrent VPN: refreshes the PIA server list, restarts gluetun and qBittorrent |
| [internet-watchdog](scripts/internet-watchdog) | `/usr/local/sbin/` | Reboots the LTE router, then the Wi-Fi bridge, when the internet is down |
| [huawei-ctl](scripts/huawei-ctl) | `/usr/local/sbin/` | API client for a Huawei B525s LTE router: info, reboot, quick setup |
| [asus-ctl](scripts/asus-ctl), [asus-ip](scripts/asus-ip) | `/usr/local/sbin/` | API client for an ASUS RT-AX55 in media bridge mode, found on the LAN by its MAC |
| [lvm-thin-metrics.sh](scripts/lvm-thin-metrics.sh) | `/usr/local/sbin/` | Exports LVM thin pool usage to Prometheus |
| [notify-planned-shutdown.sh](scripts/notify-planned-shutdown.sh) | `/usr/local/sbin/` | Tells the [DietPi watchdog](../dietpi) that a shutdown is intentional |
| [finance-update](scripts/finance-update) | `/usr/local/bin/` | Shortcut that runs the finance app updater inside LXC 109 |

## Config

| File | Purpose |
| :--- | :--- |
| [pve/lxc](config/etc/pve/lxc), [pve/qemu-server](config/etc/pve/qemu-server) | Guest definitions |
| [pve/jobs.cfg](config/etc/pve/jobs.cfg) | Weekly backup job |
| [pve/notifications.cfg](config/etc/pve/notifications.cfg) | Backup results, warnings and errors pushed to ntfy |
| [smartmontools/run.d/20ntfy](config/etc/smartmontools/run.d/20ntfy) | SMART warnings pushed to ntfy |
| [systemd/system](config/etc/systemd/system) | Services and timers for the scripts above |
| [cron.d](config/etc/cron.d), [crontab.root](config/etc/crontab.root) | Cron jobs |
| [sysctl.d/99-vhost-compaction-safety.conf](config/etc/sysctl.d/99-vhost-compaction-safety.conf) | `vm.min_free_kbytes=512MB` so the VM network thread never stalls in direct compaction |
| [sysctl.d/99-nfs-backup-safety.conf](config/etc/sysctl.d/99-nfs-backup-safety.conf) | Caps dirty page cache so big NFS writes (backups) can't starve memory reclaim |
| [sysctl.d/99-tailscale.conf](config/etc/sysctl.d/99-tailscale.conf) | IP forwarding for Tailscale |
| [modprobe.d/zfs.conf](config/etc/modprobe.d/zfs.conf) | Caps ZFS ARC on the host |
| [fstab.nfs](config/etc/fstab.nfs) | NFS mounts from TrueNAS (soft mounts + automount) |
| [pve/storage.cfg](config/etc/pve/storage.cfg) | Proxmox storage: local, LVM-thin, TrueNAS NFS backup target |

Host metrics come from `prometheus-node-exporter` (:9100, Debian package) and
[smartctl_exporter](https://github.com/prometheus-community/smartctl_exporter) (:9633, systemd service),
both scraped by the [monitoring stack](../docker/monitoring).

## Schedule

| When | Job |
| :--- | :--- |
| Every minute | `truenas-watchdog`, `internet-watchdog`, `gluetun-watchdog` timers |
| Every 5 min | `lvm-thin-metrics.timer` |
| Daily 03:30 | `huawei-daily-reboot.timer` reboots the LTE router |
| Sat 02:00 | `pct-fstrim.sh`, so the thin pool has room for backup snapshots |
| Sat 02:30 | Host config backup → TrueNAS (`/etc/cron.d/backup-host-config`) |
| Sat 03:00 | vzdump snapshot backup of all guests except TrueNAS → NFS share, zstd, 40 MB/s limit, keep last 2 (Proxmox backup job) |
| Sat 05:00 | `app-update.timer` updates the apps |
| Sun 00:00 | `update-lxcs.sh` updates OS packages in all LXC containers (root crontab) |
| Mon ~00:13 | Host `fstrim.timer` trims host filesystems (systemd default, weekly) |
| Mon 01:00 | `pct-fstrim.sh` trims all LXC volumes (`/etc/cron.d/pct-fstrim`) |
| 1st of month 04:00 | Host reboot (root crontab) |
