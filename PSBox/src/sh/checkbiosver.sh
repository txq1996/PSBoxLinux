#!/bin/bash

SN=$(cat SN)
localBiosVersion=$(dmidecode -s bios-version)
localBiosDate=$(dmidecode -s bios-release-date)
localBiosDate=$(date -d "$localBiosDate" +"%Y/%m/%d")


code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES接口调用失败"
	exit 1
fi


biosVersion=$(cat re | jq -r .biosVersion)
biosDate=$(cat re | jq -r .biosTime)
echo "LOCAL: VER=$localBiosVersion DATE=$localBiosDate      MES: VER=$biosVersion DATE=$biosDate"

if [[ -z "$biosVersion" ]]; then
    echo "BIOS版本为空，退出BIOS核对"
    sleep 10
    exit 1
fi

if [[ "$biosVersion" == "无BIOS要求" ]]; then
    echo "无BIOS要求，退出BIOS核对"
    exit 0
fi

if [[ "$biosVersion" == "DIY" ]]; then
    echo "mtm:DIY，退出BIOS核对"
    exit 0
fi

if [[ "$localBiosVersion" == "$biosVersion" ]]; then
    echo "BIOS版本核对成功"
else
    echo "BIOS版本核对失败，请检查BIOS版本"
    exit 1
fi

if [[ "$biosDate" == "null" ]]; then
    echo "bom Date为空，取消核对BIOS日期"
    exit 0
fi

if [[ "$localBiosDate" == "$biosDate" ]]; then
    echo "BIOS时间核对成功"
else
    echo "BIOS时间核对失败，请检查BIOS时间"
    exit 1
fi