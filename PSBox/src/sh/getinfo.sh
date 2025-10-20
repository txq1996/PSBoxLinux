#!/bin/bash

SN=$(cat SN)
localBiosVersion=$(dmidecode -s bios-version)
localBiosDate=$(dmidecode -s bios-release-date)
localBiosDate=$(date -d "$localBiosDate" +"%Y/%m/%d")


code=$(curl -s -o SNINFO -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat SNINFO
	rm -rf SNINFO
	echo "MES接口调用失败"
	exit 1
fi

mtm=$(cat SNINFO | jq .mtm -r)

echo "MES信息读取成功"
rm -rf SNINFO
code=$(curl -s -o res -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/test/firstarticl?PN=$mtm" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat res
	rm -rf res
	echo "测试接口调用失败"
	exit 1
fi

code=$(cat res | jq .code -r)
if [[ "$code" != "0" ]]; then
	cat res
	rm -rf res
	echo "测试接口调用失败"
	exit 1
fi

cat res | jq .data -r > First.info
rm -rf res

echo "首件信息读取完成"