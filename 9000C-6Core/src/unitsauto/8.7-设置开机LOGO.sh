#!/bin/bash
path=$(pwd)

flag="flag/setlogo"



if [ ! -f "$flag" ]; then
	cd bin/SetLogo
	./Set_Logo logo.bmp
	if [[ $?  != '1' ]] 
	then
		echo "开机LOGO设置失败"
		exit 1
	fi
	cd $path
	touch "$flag"
	echo "开机LOGO设置成功，系统即将重启"
	sync
	sleep 10
	reboot
	sleep 1000
	exit 9
fi




touch pass/$(basename "$0").pass

exit 0