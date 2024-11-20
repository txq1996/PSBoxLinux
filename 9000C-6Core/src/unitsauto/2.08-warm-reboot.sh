#!/bin/bash
total=10
flag="flag/warm-reboot-count"

if [ ! -f "$flag" ]; then
	echo "1" > "$flag"
fi

count=$(cat $flag)
if [ $count -le $total ]; then
	# 倒计时总秒数
	SECONDS_LEFT=10
	echo "$SECONDS_LEFT秒后开始第[$count/$total]次warm reboot"
	sleep $SECONDS_LEFT
	echo $((count + 1)) > "$flag"
	sync
	reboot
	sleep 10
	exit 0
fi


touch pass/$(basename "$0").pass
exit 0