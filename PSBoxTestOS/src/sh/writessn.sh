#!/bin/bash
SN=$(cat SN)

code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi


dmidecode -s system-serial-number | grep "$SN"
if [[ $? -eq 0 ]]
then
	echo "SSN校验成功 $SN"
else
	echo "SSN校验失败 开始写入 $SN"
	#echo -e "1\n4\n$SN" | bin/OsTools-LA spi -s
	modprobe i2c-dev
	res=$(bin/dmitool -t1 -n4 --info="$SN")
	echo "[$res]"
	if [[ $res =~ 'success' ]]
	then
		sleep 5
		echo "SSN写入完成，系统即将重启"
		awk -F. '{print $1}' /proc/uptime > TestLog/BurnInLog/$(date +%Y%m%d%H%M%S)
		touch FlagRecordBurnInTime
		sync
		reboot
		sleep 999
		exit 0
	fi
	echo "SSN写入失败"
	exit 1
fi


exit 0