#!/bin/bash
BSN=$(dmidecode -t2 | grep 'Serial Number' | awk -F ':' '{print $2}' | xargs)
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


code=$(curl -s -o SNINFO -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/sn?SN=$SN&KEY=652605571" -H 'accept: */*')
SNINFO=$(cat SNINFO)

if [[ $code  != '200' ]] 
then
	echo $SNINFO
	rm -rf SNINFO
	exit 1
fi







MTM=$(cat SNINFO | jq -r .mtm)



code=$(curl -s -o /tmp/firstinfo -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/test/firstarticl?PN=$MTM" -H "accept: */*")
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






MTM=$(cat SNINFO | jq -r .mtm)
code=$(curl -s -o update.zip -w "%{http_code}" -X 'GET' "http://10.1.1.200:8080/chfs/shared/SHARE/Release/Linux/MTM/$MTM.zip?download=1" -H 'accept: */*')
if [[ $code  != '200' ]] 
then
	echo "机型升级包获取失败"
else
	echo "机型升级包获取成功"
	unzip -O utf8 -o update.zip 
	rm -rf update.zip 
	echo "数据解压完成,程序即将重启"
	pkill python3
fi


touch pass/$(basename "$0").pass
echo "软件即将重启"
sleep 1
pkill -9 -f "python3 main.py"

exit 0
