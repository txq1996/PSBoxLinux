#!/bin/bash
export LANG=C
export LC_ALL=C
#CPU
echo "CPU : 核心数:`lscpu -J | jq -r '.lscpu[] | select(.field=="CPU(s):").data'` 架构:`lscpu -J | jq -r '.lscpu[] | select(.field=="Architecture:").data'` 型号:`lscpu -J | jq -r '.lscpu[] | select(.field=="Model name:").data'`"
#主板
echo "主板: 型号:`dmidecode -s baseboard-product-name` 制造商:`dmidecode -s baseboard-manufacturer`"
#BIOS
echo "BIOS: 供应商:`dmidecode -s  bios-vendor` 版本:`dmidecode -s bios-version` 日期:`dmidecode -s bios-release-date`"
#系统
echo "系统: 版本:`cat /etc/os-release | grep PRETTY_NAME= | awk -F= '{print $2}' | tr -d '"'` 内核:`uname -r|xargs echo -n`"
#内存
dmidecode -t memory  | sed 's/^[[:space:]]*//' | grep -E '^Manufacturer:|^Size:|^Manufacturer：|^Size：' | grep -Ev 'No Module Installed|Not Specified|Unknown' | sed 's/Size/容量/'|sed 's/Manufacturer/制造商/' |awk '{if (NR%2) printf "内存: "$0 " "; else print $0;}'

#硬盘
lsblk -Jdo NAME,SIZE,PATH,MODEL | jq -r '.[][]|"硬盘: 型号:\(.model) 容量:\(.size) 路径:\(.path)"' | grep -Ev "/dev/sr|/dev/loop"
lsblk -Jdo NAME,SIZE,PATH,MODEL | jq -r '.[][]|"硬盘: 型号:\(.model) 路径:\(.path)"' | grep -E "/dev/sr"


#显卡
 lshw -quiet -class display | grep product | sed -e 's/^[[:space:]]*//' -e 's/product/显卡/'
#网卡
for i in /sys/class/net/*; do
    name=$(basename "$i")
    echo "$name" | grep -Eq "^(lo|docker|br-|veth)" && continue
    echo "网卡: $name"
done

