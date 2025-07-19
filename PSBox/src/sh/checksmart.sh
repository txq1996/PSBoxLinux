#!/bin/bash
#标准
standardTime=200
standardNumbers=100
pass=0


for line in $(smartctl --scan | awk '{printf $1 "\n"}')
do
	json=$(smartctl -a $line -j)
	model_name=$(echo "$json" | jq -r '.model_name')
	power_Conut=$(echo "$json" | jq -r '.power_cycle_count')
	power_Time=$(echo "$json" | jq -r '.power_on_time.hours')
	unsafe_shutdown=$(echo "$json" | grep 'unsafe_shutdowns' | awk -F ':|,' '{ print $2 }')
	if [ -z "$power_Conut" ]; then
		echo "硬盘$line Smart读取错误"
		pass=1
	else
		info="硬盘$line 型号:$model_name 通电次数:$power_Conut次 通电时间:$power_Time时"
		if [ ! -z "$unsafe_shutdown" ]; then
			info="$info 非法关机:$unsafe_shutdown次"
		fi
		echo $info
		if((power_Conut >= standardNumbers))||((power_Time >= standardTime));then
			pass=1
		fi
	fi
done
exit $pass
