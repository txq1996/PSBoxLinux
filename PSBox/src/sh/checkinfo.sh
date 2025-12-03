#!/bin/bash
bash sh/sysinfo.sh > Current.info

if [ ! -f "First.info" ]; then
	echo "未找到首件信息"
	exit 1
fi


PASS=0



CheckList=("CPU" "主板" "内存" "硬盘" "显卡" "网卡" "BIOS" )
for Check in "${CheckList[@]}"
do
	First=$(cat First.info | grep "$Check")
	Current=$(cat Current.info | grep "$Check")
	echo "首件:$First"
	echo "当前:$Current"
	if [ "$First" = "$Current" ]; then
		echo "$Check核对PASS"
	else
		echo "$Check核对FAIL"
		PASS=1
	fi
done



exit $PASS