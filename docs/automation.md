# Automation

What updates itself, what repairs itself, and where the alerts go.

## Updates

| What | When | Tool | If it fails |
| :--- | :--- | :--- | :--- |
| Apps (Immich, *arr, Vaultwarden, Pi-hole, ...) | Sat 05:00 | [app-update](../proxmox/scripts/app-update) | Old version and data restored, ntfy message |
| OS packages in the containers | Sun 00:00 | [update-lxcs.sh](../proxmox/scripts/update-lxcs.sh) | Listed in the next app-update summary |
| New major versions (Immich 4 to 5) | by hand | `app-update --only immich --major` | Old version restored |
| Proxmox, TrueNAS | by hand | | Only reported in the weekly summary |

How `app-update` rolls back:

- **Docker apps:** the app is stopped, its data directory copied, the old image kept until the new one passes its health check.
- **Everything else:** an LVM snapshot of the container disk. `pct snapshot` refuses containers with bind mounts, so it uses LVM directly.

A release that failed is skipped until a newer one comes out. Jellyfin is held in apt so that only `app-update` upgrades it.

```
app-update --check                     # what would be updated
app-update --only radarr               # one app now
app-update --only bazarr --test-fail bazarr   # rehearse a rollback
```

## Watchdogs

| Watchdog | Runs on | Watches | Repairs |
| :--- | :--- | :--- | :--- |
| [truenas-watchdog](../proxmox/scripts/truenas-watchdog.sh) | Proxmox | TrueNAS answers ping | Restarts the TrueNAS VM |
| [internet-watchdog](../proxmox/scripts/internet-watchdog) | Proxmox | Internet | Reboots the LTE router, then the Wi-Fi bridge; restarts Tailscale |
| [gluetun-watchdog](../proxmox/scripts/gluetun-watchdog) | Proxmox | Torrent VPN | New server list, restarts gluetun and qBittorrent |
| [batcave-watch](../dietpi/scripts/batcave-watch) | DietPi | The Proxmox host itself | Alerts; can reboot the LTE router |
| [tailscale-heal](../dietpi/scripts/tailscale-heal) | DietPi | Its own Tailscale link | Restarts Tailscale |

Each one has a cooldown or a retry limit, so a fault that it cannot fix does not turn into a reboot loop.

## Alerts

| Channel | Source |
| :--- | :--- |
| ntfy | Backups, SMART, TrueNAS, watchdogs, app updates, DietPi |
| Discord | Prometheus: [rules](../docker/monitoring/alert_rules.yml) for services, disks, memory, temperature and the thin pool |

DietPi is a separate device on purpose: when the server is down, nothing on it can send an alert.
Clean shutdowns are announced to it first, so only unexpected ones raise an alarm.
