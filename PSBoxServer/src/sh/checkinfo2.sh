#!/bin/bash

if [ ! -f "First.info" ]; then
	echo "未找到首件信息"
	exit 1
fi

if [ ! -f "Current.info" ]; then
	bash sh/sysinfo.sh > Current.info
fi


PASS=0

CheckList=("系统")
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
		PASS=1
	fi
done



exit $PASS