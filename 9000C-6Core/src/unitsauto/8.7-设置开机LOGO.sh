#!/bin/bash
path=$(pwd)

cd bin/SetLogo


./Set_Logo logo.bmp
if [[ $?  != '1' ]] 
then
	echo "开机LOGO设置失败"
	exit 1
fi
echo "开机LOGO设置成功"


cd $path
touch pass/$(basename "$0").pass

exit 0