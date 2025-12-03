#!/bin/bash
rm -rf SN
BSN=$(dmidecode -t1 | grep 'Serial Number' | awk -F ':' '{print $2}' | xargs)
echo "开始根据主板SN读取MES SN BSN=$BSN"
code=$(curl -s -o /tmp/SN -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/barcode?BarCode=$BSN" -H 'accept: */*')
if [[ $code  == '200' ]] 
then
	mv /tmp/SN SN
	echo "根据主板SN读取MES SN 成功"
	cat SN
	exit 0
fi
echo "读取失败"



lsblk -J -b -d -o SERIAL,SIZE,NAME | jq --argjson min $((64 * 1024**3)) '.blockdevices[]|select(.size | tonumber > $min).serial' -r  | uniq |while read serial 
do
	echo "开始根据硬盘SN读取MES SN 硬盘SN=$serial"
	code=$(curl -s -o /tmp/SN -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/barcode?BarCode=$serial" -H 'accept: */*')
	if [[ $code  == '200' ]] 
	then
		mv /tmp/SN SN
		echo "根据硬盘SN读取MES SN 成功"
		cat SN
		break
	fi
	echo "读取失败"
done

if [[ -f SN ]]; then
    exit 0
else
    exit 1
fi


