#!/bin/bash
total=100



#创建FLAG，下次开机自动执行
autorunflag="$0.autorun"
if [ ! -f "$autorunflag" ]; then
	touch "$autorunflag"
fi



flag="reboot-count"
if [ ! -f $flag ]; then
	echo 0 > "$flag"
fi

#带参数执行 从1开始计数
if [ $# -ne 0 ]; then
	echo 1 > "$flag"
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


#测试成功，删除自动执行FLAG
rm -rf "$autorunflag"
exit 0