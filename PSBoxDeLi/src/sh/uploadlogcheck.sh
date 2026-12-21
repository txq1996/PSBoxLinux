#!/bin/bash
SN=$(cat SN)

code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi


mtm=$(cat re | jq -er .mtm) || exit 1
dlsn=$(cat re | jq -r .uwipData  | jq -er .dlLuckyNumber) || exit 1
echo "MTM:$mtm"
echo "得力SN:$dlsn"
code=$(curl -s -o MTMINFO -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/mtm?PN=$mtm" -H 'accept: */*')
MTMINFO=$(cat MTMINFO)
if [[ $code  != '200' ]] 
then
	echo "MTM信息读取错误"
	echo $MTMINFO
	rm -rf MTMINFO
	exit 1
fi
sku=$(cat MTMINFO | jq -er .hkMtmCode) || exit 1
if [[ -z "$sku" || "$sku" == "null" ]]; then
	echo "得力SKU为空"
	exit 1
fi
echo "得力SKU:$sku"
SSN=$(dmidecode -s system-serial-number)
if [[ $SSN  == $dlsn ]] 
then
	echo "系统SN验证成功 $dlsn"
else
	echo "系统SN验证失败 得力SN:$dlsn  系统SN:$SSN"
	exit 1
fi



SSKU=$(dmidecode -s system-sku-number)
if [[ $SSKU  == $sku ]] 
then
	echo "系统SKU验证成功 $sku"
else
	echo "系统SKU验证失败 得力SKU:$sku  系统SKU:$SSKU"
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