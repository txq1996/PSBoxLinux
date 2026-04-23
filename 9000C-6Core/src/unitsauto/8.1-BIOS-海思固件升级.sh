#!/bin/bash



#带一个参数为静默
dpkg -i bin/hw-py-updateapp_1.1.52_arm64.deb

if [[ $? != '0' ]] 
then
	echo "升级错误"
	exit 1
fi


touch pass/$(basename "$0").pass
echo "BIOS升级完成，系统即将重启"

sleep 10


reboot
sleep 10
exit 0