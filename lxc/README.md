# Inside the containers

| Path | Installed as |
| :--- | :--- |
| [journald-size-cap.conf](journald-size-cap.conf) | `/etc/systemd/journald.conf.d/size-cap.conf` in every container |
| [finance](finance) | Updater (`/usr/local/bin`) and systemd units of my finance app |
| [immich/logrotate-immich](immich/logrotate-immich) | `/etc/logrotate.d/immich` |
| [jellyfin/encoding.xml](jellyfin/encoding.xml) | `/etc/jellyfin/encoding.xml`: VAAPI on a Skylake iGPU, which cannot decode 10-bit HEVC |
| [nginx-proxy-manager](nginx-proxy-manager) | `/data/nginx/custom/http_top.conf` and the proxy host for Immich: HTTP/2, no buffering, large uploads |
| [bentopdf/21clean-cache](bentopdf/21clean-cache) | `/etc/apt/apt.conf.d/`: empties the apt cache weekly |
