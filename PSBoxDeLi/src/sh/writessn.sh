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
	if ! dmidecode -s system-serial-number | grep -qFx "$dlsn" || ! dmidecode -s system-sku-number | grep -qFx "$sku"; then
		modprobe i2c-dev
		bin/dmitool -t1 -n4 --info="$dlsn"
		bin/dmitool -t1 -n5 --info="$sku"
		if ! dmidecode -s system-serial-number | grep -qFx "$dlsn" || ! dmidecode -s system-sku-number | grep -qFx "$sku"; then
			echo "写入完成，但是校验失败，可能需要重启生效，系统即将重启"
			sleep 5
			reboot
			sleep 999
			exit 1
		else
			echo "写入成功"
			exit 0
		fi

	else
		echo "信息已存在，无需重复写入"
		exit 0
	fi
echo "未知错误"
exit 1