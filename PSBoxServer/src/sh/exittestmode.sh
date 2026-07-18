#!/bin/bash

if [ ! -f "PASS" ]; then
	echo "未测试完成，无法退出"
	exit 1
fi

SN=$(cat SN)

code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi


code=$(curl -s -o re -w "%{http_code}" -X 'POST' "http://10.3.2.200:5010/api/grub/grubmode?SN=$SN&IsTestMode=false"  -H 'accept: */*'   -d '')
if [[ $code  != '200' ]] 
then
	cat re
	echo "测试模式退出失败"
	exit 1
fi

echo "测试模式退出成功,开始删除引导"
rm -rf /boot/efi/* && echo "引导删除成功，重启后进入PXE引导"

sync

