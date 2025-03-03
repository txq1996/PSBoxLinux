#!/bin/bash


bash bin/HISIFW/FW2320218.sh

if [[ $? != '0' ]] 
then
	echo "升级错误"
	exit 1
fi

touch pass/$(basename "$0").pass
echo "HISI固件升级完成，系统即将重启"

sleep 10


reboot
sleep 10
exit 0