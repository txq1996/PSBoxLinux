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
code=$(curl -s -o update.zip -w "%{http_code}" -X 'GET' "http://10.1.1.200:8080/chfs/shared/SHARE/Release/Linux/MTM/$MTM.zip?download=1" -H 'accept: */*')
if [[ $code  != '200' ]] 
then
	echo "机型信息获取失败"
	cat update.zip
	exit 1
fi

echo "机型信息获取成功"
unzip -O utf8 -o update.zip 
rm -rf update.zip 

echo "数据解压完成,程序即将重启"
sleep 3
touch pass/$(basename "$0").pass
pkill python3
exit 0
