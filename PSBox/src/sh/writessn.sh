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

