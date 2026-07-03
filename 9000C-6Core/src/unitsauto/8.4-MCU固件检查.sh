#!/bin/bash
res=$(bin/HuaweiECtool/HuaweiECtool /ecver /ver | awk -F ':' '{print $2}')
bom=1.221

echo "本机:$res"

if [[ $res != $bom ]] 
then
	echo "需要升级MCU固件,开始升级"
	bash bin/MCU/ECLESS_MCU_V1221_0180_Update.sh 1
	if [[ $? != '0' ]] 
	then
		echo "升级错误"
		exit 1
	fi
	echo "升级商用MCU成功，系统即将重启"
	sleep 10
	reboot
	sleep 10
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0