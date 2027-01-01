# DietPi

A Raspberry Pi Zero 2 W that watches the Proxmox host from the outside.

| Script | Installed as | Purpose |
| :--- | :--- | :--- |
| [batcave-watch](scripts/batcave-watch) | `/usr/local/bin/` | Every minute: is the server up, did it reboot unexpectedly, is Prometheus alive. Messages that ntfy does not accept are queued and retried |
| [tailscale-heal](scripts/tailscale-heal) | `/usr/local/bin/` | Restarts `tailscaled` when it loses the coordination server while the internet works |
| [batcave-up](scripts/batcave-up) | `/usr/local/bin/` | Turns the server on with Wake-on-LAN |
| [huawei-ctl](../proxmox/scripts/huawei-ctl) | `/usr/local/sbin/` | Same router client as on the Proxmox host |

Cron entries are in [cron.d](cron.d). Before use, set your own MAC address in `batcave-up` and the hours in `batcave-watch`
when the router may be rebooted. Needs `/root/ntfy-topic` and `/root/.huawei-pass`.

`batcave-watch` has test switches (`STATE`, `HOST_URL`, `NTFY_URL`, `DRY_RUN=1`) for trying it without sending alerts or rebooting anything.
