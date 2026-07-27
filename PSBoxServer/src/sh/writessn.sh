#!/bin/bash
SN=$(cat SN)

rm -rf re
code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi

NeddWrite=0
SS=$SN
#SM="IFLYTEK INTELLIGENT"
#TODO  SP="国内版HuaKun DT618C B1；海外版HuaKun AT600W (DT)"

SP="HuaKun DT618C B1"
npu-smi info | grep A2G4 && SP="HuaKun AT600W (DT)"
TSS=$(dmidecode -s system-serial-number)
TSP=$(dmidecode -s system-product-name)
#TSM=$(dmidecode -s system-manufacturer)

echo "system-serial-number: $TSS"
echo "system-product-name : $TSP"
#echo "system-manufacturer : $TSM"

if [[ "$TSS" != "$SS" ]] 
then
	NeddWrite=1
fi
#if [[ "$TSM" != "$SM" ]] 
#then
#	NeddWrite=1
#fi
if [[ "$TSP" != "$SP" ]] 
then
	NeddWrite=1
fi


if [[ $NeddWrite -eq 0 ]];then
	echo "校验成功"
else
	echo "校验失败，开始写入"
	echo "开始写入SS:$SS"
	ipmitool raw 0x30 0x90 0x05 0x02 0x03 0x04 0x00 0x0a
	ipmitool raw 0x30 0x90 0x04 0x02 0x03 0x04 0x00 $(printf "0x%02x\n" "${#SS}") $(echo -n "$SS" | od -A n -t x1 -v | sed -e 's/^ *//' -e '/^$/d' -e 's/ / 0x/g' -e 's/^/0x/')
	ipmitool raw 0x30 0x90 0x06 0x02 0xAA
	
	#echo "开始写入SM:$SM"
	#ipmitool raw 0x30 0x90 0x05 0x02 0x03 0x00 0x00 0x0a
	#ipmitool raw 0x30 0x90 0x04 0x02 0x03 0x00 0x00 $(printf "0x%02x\n" "${#SM}") $(echo -n "$SM" | od -A n -t x1 -v | sed -e 's/^ *//' -e '/^$/d' -e 's/ / 0x/g' -e 's/^/0x/')
	#ipmitool raw 0x30 0x90 0x06 0x02 0xAA

	echo "开始写入SP:$SP"
	ipmitool raw 0x30 0x90 0x05 0x02 0x03 0x01 0x00 0x0a
	ipmitool raw 0x30 0x90 0x04 0x02 0x03 0x01 0x00 $(printf "0x%02x\n" "${#SP}") $(echo -n "$SP" | od -A n -t x1 -v | sed -e 's/^ *//' -e '/^$/d' -e 's/ / 0x/g' -e 's/^/0x/')
	ipmitool raw 0x30 0x90 0x06 0x02 0xAA

	echo "写入完成，系统即将重启"
	awk -F. '{print $1}' /proc/uptime > TestLog/BurnInLog/$(date +%Y%m%d%H%M%S)
	touch FlagRecordBurnInTime
	sync
	sleep 5
	reboot
	exit 1
fi



exit 0