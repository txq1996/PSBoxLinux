#!/bin/bash
SN=$(cat SN)
ARCH=$(uname -m)

code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi


mtm=$(cat re | jq -er .mtm) || exit 1
echo "MTM:$mtm"

code=$(curl -s -o MTMINFO -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/mtm?PN=$mtm" -H 'accept: */*')
MTMINFO=$(cat MTMINFO)
if [[ $code  != '200' ]] 
then
	echo "MTM信息读取错误"
	echo $MTMINFO
	rm -rf MTMINFO
	exit 1
fi
productModel=$(cat MTMINFO | jq .productModel -r | tr -d '[一-龥]')
echo "productModel: $productModel"



if cat re | jq '.bom' | grep '"pn"' | grep -E 'PS02050000119901|PS02050099911601|PS02050014600H01|PS02050099912U01|PS02050099912V01|PS02050014600U01|PS02050014600T01|PS02050000127K01' > /dev/null; then
	echo "匹配成功，进入龙芯 写入SM SP SN 分支"
	if ! dmidecode -s system-serial-number | grep -qFx "$SN" || ! dmidecode -s system-manufacturer | grep -qFx "IPASON" || ! dmidecode -s system-product-name | grep -qFx "$productModel"; then
	

		#pushd "bin/kldmi-loongarch64/" > /dev/null
		#./kldmi --sn=$SN
		#./kldmi --mfr=IPASON
		#./kldmi --prodname=$productModel
		#popd > /dev/null
		modprobe i2c-dev
		bin/dmitool -t1 -n1 --info="IPASON"
		bin/dmitool -t1 -n2 --info="$productModel"
		bin/dmitool -t1 -n4 --info="$SN"
		if ! dmidecode -s system-serial-number | grep -qFx "$SN" || ! dmidecode -s system-manufacturer | grep -qFx "IPASON" || ! dmidecode -s system-product-name | grep -qFx "$productModel"; then
			echo "SM SP SN写入完成，但是校验失败，可能需要重启生效，系统即将重启"
			sleep 5
			reboot
			sleep 999
			exit 1
		else
			echo "SM SP SN写入成功"
			exit 0
		fi

	else
		echo "信息已存在，无需重复写入"
		exit 0
	fi
fi

echo "进入SN写入分支"
dmidecode -s system-serial-number | grep "$SN"
if [[ $? -eq 0 ]]
then
	echo "SSN校验成功 $SN"
	exit 0
else
	echo "SSN校验失败 开始写入 $SN"
	case "$ARCH" in
		x86_64)
			echo "amd64"
			bin/ByoDmi-amd64 -type 1 0 7 "$SN"
			#KL
			pushd "bin/kldmi/" > /dev/null
			./kldmi --sn=$SN
			popd > /dev/null
			;;
		aarch64)
			echo "arm64"
			#BYO 
			bin/ByoDmi-arm64 -type 1 0 7 "$SN"
			#D3000
			if dmidecode -s processor-version 2>/dev/null | grep -q D3000; then
				pushd "bin/kldmi-arm64/" > /dev/null
				./kldmi --plat="FT-D3000" --sn=$SN
				popd > /dev/null
			fi
			;;
		loongarch64)
			echo "loongarch64"
			modprobe i2c-dev
			bin/dmitool -t1 -n4 --info="$SN"
			;;
		*)
        echo "unknown: $ARCH"
		exit 1
        ;;
	esac

	dmidecode -s system-serial-number | grep "$SN"
	if [[ $? -eq 0 ]]
	then
		echo "SSN校验成功 $SN"
		exit 0
	fi
	echo "SSN写入完成，但是校验失败，可能需要重启生效，系统即将重启"
	sleep 5
	reboot
	sleep 999
	exit 
fi

