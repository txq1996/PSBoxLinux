#!/bin/bash
set -e
MIN_SIZE=$((120 * 1024 * 1024 * 1024))
for dev in $(lsblk -dn -o NAME,TYPE | awk '$2=="disk"{print $1}'); do
    case "$dev" in
        sd*|hd*|nvme*n*|mmcblk*) ;;
        *) continue ;;
    esac
    dev_path="/dev/$dev"
    size=$(blockdev --getsize64 "$dev_path" 2>/dev/null)
    [ -z "$size" ] && continue
    [ "$size" -lt "$MIN_SIZE" ] && continue
    lsblk -n "$dev_path" -o TYPE | grep -q '^part$' && continue
    blkid "$dev_path" >/dev/null 2>&1 && continue
    echo "开始硬盘分区:$dev_path"
    mkfs.ext4 -F "$dev_path"
    echo "完成硬盘分区:$dev_path"
done
