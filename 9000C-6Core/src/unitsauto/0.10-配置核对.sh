#!/bin/bash
bash sh/sysinfo.sh > Current.info

if [ ! -f "First.info" ]; then
	echo "未找到首件信息"
	exit 1
fi




CheckList=("CPU" "主板" "内存" "硬盘" "显卡" "光驱" "网卡")
for Check in "${CheckList[@]}"
do
	cat First.info | grep "$Check" > /tmp/FirstCheck.info
	cat Current.info | grep "$Check" > /tmp/CurrentCheck.info
	echo -n "首件:"
	cat /tmp/FirstCheck.info
	echo -n "当前:"
	cat /tmp/CurrentCheck.info
	if diff --strip-trailing-cr /tmp/FirstCheck.info /tmp/CurrentCheck.info > /dev/null 2>&1; then
		echo "$Check核对PASS"
	else
		echo "$Check核对FAIL"
		exit -1
	fi
done





touch /run/pass/$(basename "$0").pass
exit 0
