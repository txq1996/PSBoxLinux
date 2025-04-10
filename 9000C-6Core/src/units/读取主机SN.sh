#!/bin/bash
BSN=$(dmidecode -t1 | grep 'Serial Number' | awk -F ':' '{print $2}' | xargs)
echo "主板SN:$BSN;开始读取MES主机SN"
code=$(curl -s -o SN -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/barcode?BarCode=$BSN" -H 'accept: */*')
if [[ $code  != '200' ]] 
then
	echo "MES主机SN读取失败"
	cat SN
	rm -rf SN
	exit 1
fi
SN=$(cat SN)
echo "MES主机SN读取成功:$SN"
touch pass/$(basename "$0").pass
echo "程序即将重启"
sleep 3
touch pass/$(basename "$0").pass
pkill python3
exit 0