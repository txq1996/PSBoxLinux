#!/bin/bash
#0表示是HDD/UFS启动，1是磁盘启动，2是pxe启动，3是USB启动,按需编辑数字顺序

rm -rf flag/AutoRun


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


mount -o rw,remount /boot/efi && echo "挂载boot/efi可读写"

rm -rf /boot/efi/* || exit 1

#直接删除EFI分区 进入PXE安装
# echo "HwBootOrder=2013" > /boot/efi/EFI/BOOT/HwBootOrder.ini && echo "启动项修改成功"

sync
echo "系统即将重启"
sleep 5
init 6
sleep 10
