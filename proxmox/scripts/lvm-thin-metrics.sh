#!/bin/bash
# Export LVM thin pool usage for node_exporter's textfile collector.
# vzdump snapshots fail once pve/data passes 80% (thin_pool_autoextend_threshold, no VG room to extend).
set -euo pipefail
PATH=/usr/sbin:/usr/bin:/sbin:/bin
OUT=/var/lib/prometheus/node-exporter/lvm_thin.prom
TMP=$(mktemp "$OUT.XXXX")
{
  echo "# HELP lvm_thin_data_percent Thin pool data usage in percent."
  echo "# TYPE lvm_thin_data_percent gauge"
  echo "# HELP lvm_thin_metadata_percent Thin pool metadata usage in percent."
  echo "# TYPE lvm_thin_metadata_percent gauge"
  lvs --noheadings --nosuffix --separator ' ' -o vg_name,lv_name,data_percent,metadata_percent -S 'lv_attr=~^t' |
    while read -r vg lv data meta; do
      echo "lvm_thin_data_percent{vg=\"$vg\",lv=\"$lv\"} $data"
      echo "lvm_thin_metadata_percent{vg=\"$vg\",lv=\"$lv\"} $meta"
    done
} > "$TMP"
chmod 644 "$TMP"; mv "$TMP" "$OUT"
