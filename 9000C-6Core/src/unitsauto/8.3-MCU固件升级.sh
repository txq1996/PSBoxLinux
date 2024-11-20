#!/bin/bash


bash bin/MCU/PanguX_ECLESS_MCU_software_0501014481_V1011_0170_Update.sh 1

if [[ $? != '0' ]] 
then
	echo "升级错误"
	exit 1
fi

touch pass/$(basename "$0").pass
echo "MCU升级完成，系统即将重启"

sleep 10


reboot
sleep 10
exit 0