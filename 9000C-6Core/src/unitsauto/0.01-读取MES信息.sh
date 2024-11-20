#!/bin/bash
rm -rf update.zip 

if [ ! -f "SN" ]; then
	echo  "SN读取失败"
	exit 1
fi

SN=$(cat SN)
code=$(curl -s -o SNINFO -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/sn?SN=$SN&KEY=652605571" -H 'accept: */*')
SNINFO=$(cat SNINFO)

if [[ $code  != '200' ]] 
then
	echo $SNINFO
	rm -rf SNINFO
	exit 1
fi

SNINFO=$(cat SNINFO)
MTM=$(cat SNINFO | jq -r .mtm)
code=$(curl -s -o update.zip -w "%{http_code}" -X 'GET' "http://10.1.1.200:8080/chfs/shared/SHARE/Release/Linux/9000C/mtm/$MTM.zip?download=1" -H 'accept: */*')
if [[ $code  != '200' ]] 
then
	echo "机型信息获取失败"
	cat update.zip
	exit 1
fi

echo "机型信息获取成功"
unzip -O utf8 -o update.zip 
rm -rf update.zip 

echo "数据解压完成"

touch pass/$(basename "$0").pass
exit 0