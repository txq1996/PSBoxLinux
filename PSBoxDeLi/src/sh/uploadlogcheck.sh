#!/bin/bash
SN=$(cat SN)

code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi

SSN=$(dmidecode -s system-serial-number)
if [[ $SSN  == $SN ]] 
then
	echo "系统SN验证成功 $SN"
else
	echo "系统SN验证失败 $SN "
	echo "MES SN: $SN"
	echo "系统SN: $SSN"
	exit 1
fi



if  cat re | jq .description -r | grep -q '试用' 
then
	bash sh/checkactive.sh
	code=$?
	if [[ $code  == '0' ]] 
	then
		echo "错误 “机型描述” 中含有“试用” 字符，实物已激活"
		exit 1
	fi
fi



exit 0