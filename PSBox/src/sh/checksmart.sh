#!/bin/bash
#标准
standardTime=100
standardNumbers=100
pass=0
smartctl=smartctl
declare -u mf=`dmidecode -s processor-manufacturer`
declare -u os=`cat /etc/issue | xargs`

if [[ $mf =~ 'LOONGSON' ]]&&[[ $os =~ 'LOONGNIX' ]];then
    smartctl=bin/loongnix/smartctl
fi

for line in `$smartctl --scan | awk '{printf $1 "\n"}'`
do
	#判断使用次数是否超标
	power_Conut=`$smartctl -a $line -j | jq .power_cycle_count`
	power_Time=`$smartctl -a $line -j | jq .power_on_time.hours`
	#判断使用时长是否超标
	if ((power_Conut=="null")); then
		echo "硬盘$line Smart读取错误"
		pass=1
	else
		echo "硬盘$line 使用次数:$power_Conut次 使用时间:$power_Time时"
		if((power_Conut >= standardNumbers))||((power_Time >= standardTime));then
			pass=1
		fi
	fi
done
exit $pass
