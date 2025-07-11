#!/bin/bash
export LANG=C
export LC_ALL=C

#CPU
echo "CPU  核心数:`lscpu -J | jq -r '.lscpu[] | select(.field=="CPU(s):").data'` 架构:`lscpu -J | jq -r '.lscpu[] | select(.field=="Architecture:").data'` 型号:`lscpu -J | jq -r '.lscpu[] | select(.field=="Model name:").data'`"
#主板
echo "主板 型号:`dmidecode -s baseboard-product-name` 制造商:`dmidecode -s baseboard-manufacturer`"
#BIOS
echo "BIOS 供应商:`dmidecode -s  bios-vendor` 版本:`dmidecode -s bios-version` 日期:`dmidecode -s bios-release-date`"
#系统
echo "系统 版本:`cat /etc/issue|xargs echo -n` 内核:`uname -r|xargs echo -n` 计算机名:`uname -n|xargs echo -n`"
#内存
#dmidecode -t memory  | sed 's/^[[:space:]]*//' | grep -E '^Manufacturer:|^Size:|^Manufacturer：|^Size：' | grep -Ev 'No Module Installed|Not Specified' | sed 's/Size/容量/'|sed 's/Manufacturer/制造商/' |awk '{if (NR%2) printf "内存 "$0 " "; else print $0;}'
dmidecode -t memory  | sed 's/^[[:space:]]*//' | grep -E '^Manufacturer:|^Size:|^Manufacturer：|^Size：|^Speed' | grep -Ev 'No Module Installed|Not Specified' | sed -e 's/Size/容量/' -e 's/Manufacturer/制造商/' -e 's/Speed/速度/' |awk '{if (NR%3) printf "内存 "$0 " "; else print $0;}'
#lshw -quiet -class memory -json | jq -r 'map(select(.id=="memory"))[].children' | jq -r '.[]|"内存 制造商:\(.vendor) 容量:\(.size/1024/1024/1024|floor)GB"'
#硬盘 #忽略100G以下的硬盘
lsblk -Jbdo SIZE,PATH,MODEL,NAME,TYPE | jq -r '.blockdevices|map(select(.type=="disk" and .size > 100*1024*1024*1024))' | jq -r '.[]|"硬盘 路径:\(.path) 容量:\(.size/1024/1024/1024|floor)GB"'
#光驱
lsblk -Jbdo SIZE,PATH,MODEL,NAME,TYPE | jq -r '.blockdevices|map(select(.type=="rom"))' | jq -r '.[]|"光驱 型号:\(.model) 路径:\(.path)"'
#分区
lsblk -Jlno NAME,TYPE,MOUNTPOINT,SIZE,PATH | jq -r '.blockdevices|map(select(.type=="part" or .type=="lvm"))' | jq -r '.[]|"分区 路径:\(.path) 容量:\(.size) 挂载点:\(.mountpoint)"'
#显卡
lshw -quiet -class display -json | jq -r '.[] | "显卡 型号:\(.product) 驱动:\(.configuration.driver)"'
#网卡
lshw -quiet -class network -json | jq -r '.[] | "网卡 型号:\(.product) \(.logicalname)  驱动:\(.configuration.driver)"'

#软件
echo -n "软件:"
for app in `find /usr/share/applications/ -type f -name "*.desktop"`
do
        echo -n ''
        echo -n "`cat $app |grep '^Name='| sed 's/Name=//' | head -n 1`"
        echo -n '、'
done
echo 
