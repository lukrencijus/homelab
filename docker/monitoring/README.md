# Monitoring

| File | Runs |
| :--- | :--- |
| [docker-compose.yml](docker-compose.yml) | Prometheus and Grafana, as a Portainer stack named `monitoring` |
| [extra-compose.yml](extra-compose.yml) | Alertmanager and Blackbox exporter, project `monitoring-extra`, on the same network. The long volume name is an existing anonymous volume; use any name in a new setup |

The configs live in `/opt/monitoring` in the container. Grafana uses the public dashboards *Node Exporter Full*,
*smartctl_exporter* and *Blackbox Exporter (HTTP prober)*.
