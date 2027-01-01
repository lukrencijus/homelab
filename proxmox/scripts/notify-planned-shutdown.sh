#!/bin/bash
# Runs from planned-shutdown-notify.service on every clean poweroff/reboot and tells the
# dietpi watchdog (batcave-watch) it is intentional. A freeze/crash never gets here, so dietpi alerts.
PATH=/usr/sbin:/usr/bin:/sbin:/bin
if systemctl list-jobs --no-legend 2>/dev/null | grep -qE '(reboot|kexec)\.target'; then kind=reboot; else kind=poweroff; fi
for h in DIETPI_TAILSCALE_IP 192.168.8.103 dietpi; do
    if timeout 15 ssh -o BatchMode=yes -o ConnectTimeout=5 -o HostKeyAlias=dietpi root@"$h" \
        "/usr/local/bin/batcave-watch planned $kind"; then
        echo "dietpi notified via $h: planned $kind"; exit 0
    fi
done
echo "could not notify dietpi (planned $kind)"; exit 0
