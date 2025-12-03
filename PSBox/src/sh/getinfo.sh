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

code=$(curl -s -o /tmp/firstinfo -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/test/firstarticl?PN=$mtm" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat /tmp/firstinfo
	rm -rf /tmp/firstinfo
	echo "测试接口调用失败"
	exit 1
fi

code=$(cat /tmp/firstinfo | jq .code -r)
if [[ "$code" != "0" ]]; then
	cat /tmp/firstinfo
	rm -rf /tmp/firstinfo
	echo "测试接口调用失败"
	exit 1
fi

cat /tmp/firstinfo | jq .data -r > First.info
rm -rf /tmp/firstinfo

echo "首件信息读取完成"