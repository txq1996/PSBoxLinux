#!/bin/bash
SN=$(cat SN)

code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi

XFSN=$(cat re | jq .xfLuckyNumber -r)

dmidecode -s system-serial-number | grep "$XFSN"
if [[ $? -eq 0 ]];then
	echo "SN校验成功 $XFSN"
else
	SS=$XFSN
	echo "开始写入SS:$SS"
	ipmitool raw 0x30 0x90 0x05 0x02 0x03 0x04 0x00 0x0a
	ipmitool raw 0x30 0x90 0x04 0x02 0x03 0x04 0x00 $(printf "0x%02x\n" "${#SS}") $(echo -n "$SS" | od -A n -t x1 -v | sed -e 's/^ *//' -e '/^$/d' -e 's/ / 0x/g' -e 's/^/0x/')
	ipmitool raw 0x30 0x90 0x06 0x02 0xAA

	SM="IFLYTEK INTELLIGENT"
	echo "开始写入SM:$SM"
	ipmitool raw 0x30 0x90 0x05 0x02 0x03 0x00 0x00 0x0a
	ipmitool raw 0x30 0x90 0x04 0x02 0x03 0x00 0x00 $(printf "0x%02x\n" "${#SM}") $(echo -n "$SM" | od -A n -t x1 -v | sed -e 's/^ *//' -e '/^$/d' -e 's/ / 0x/g' -e 's/^/0x/')
	ipmitool raw 0x30 0x90 0x06 0x02 0xAA

	#写入 SP
	#SP="ChiYu Series"
	#ipmitool raw 0x30 0x90 0x05 0x02 0x03 0x01 0x00 0x0a
	#ipmitool raw 0x30 0x90 0x04 0x02 0x03 0x01 0x00 $(printf "0x%02x\n" "${#SP}") $(echo -n "$SP" | od -A n -t x1 -v | sed -e 's/^ *//' -e '/^$/d' -e 's/ / 0x/g' -e 's/^/0x/')
	#ipmitool raw 0x30 0x90 0x06 0x02 0xAA

	echo "写入完成，系统即将重启"
	awk -F. '{print $1}' /proc/uptime > TestLog/BurnInLog/$(date +%Y%m%d%H%M%S)
	touch FlagRecordBurnInTime
	sync
	sleep 5
	reboot
	exit 1
fi



exit 0