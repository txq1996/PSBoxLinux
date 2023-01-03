#!/bin/sh
#标准
standardTime=100
standardNumbers=100
pass=0
smartctl --scan || exit 1
for line in `smartctl --scan |awk '{printf $1 "\n"}'`
do
	echo disk:$line
	#判断使用次数是否超标
	power_Conut=`smartctl -a $line -j | jq .power_cycle_count`
	if((power_Conut >= standardNumbers));then
		echo $line使用次数超标!使用次数:$power_Conut次
		pass=1
	elif((power_Conut=="null"));then
		echo $line使用次数读取失败! $power_Conut
		pass=1
	else
		echo $line使用次数:$power_Conut次
	fi

	#判断使用时长是否超标
	power_Time=`smartctl -a $line -j | jq .power_on_time.hours`
	if ((power_Time >= standardTime)); then
		echo $line使用时长超标!使用时间:$power_Time小时
		pass=1
	elif((power_Time=="null"));then
		echo $line使用时长读取失败! $power_Time
		pass=1
	else
		echo $line使用时长:$power_Time小时
	fi
done
exit $pass
