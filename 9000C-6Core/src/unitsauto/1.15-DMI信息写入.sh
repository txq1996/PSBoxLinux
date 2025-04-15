#!/bin/bash

SN=$(cat SN)
path=$(pwd)

mount -o rw,remount /boot/efi

#判断是否已经存在，存在则删除
if [ -f "/boot/efi/EFI/BOOT/DMI.bin" ]; then
	rm -rf /boot/efi/EFI/BOOT/DMI.bin
fi


#判断是否已经写入SN，已经写入则不在写入
BSN=$(dmidecode -t11 | grep 'String 2' | awk -F ':' '{print $2}' | xargs)
if [[ $BSN == $SN ]] 
then
	echo "DMI信息校验成功"
	touch pass/$(basename "$0").pass
	exit 0
fi

echo "DMI信息校验失败，开始写入DMI信息"


echo "开始读取MTM信息 "

mtm=$(cat SNINFO | jq -r .mtm || exit 1)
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

MTMINFO=$(cat MTMINFO)
echo "MTM信息读取成功，开始读取productModel"

#读取
productModel=$(cat MTMINFO | jq .productModel -r | tr -d '[一-龥]')

echo "productModel: $productModel ，开始写入DMI"

#进入DMI文件目录，开始写入DMI信息
cd bin/DMI
cat > "DMI.ini" << EOF
Type1_ProductName=$productModel
Type1_Manufacturer=IPASON
Type11_String2=$SN
EOF

./DMI.out 

if [ ! -f "DMI.bin" ]; then
	echo  "DMI.bin 生成失败"
	exit 1
fi

cp DMI.bin /boot/efi/EFI/BOOT/DMI.bin || exit 1
echo "DMI文件写入完成，10s后系统即将重启"

#返回测试软件目录
cd $path
sync
sleep 10
reboot
sleep 10
exit 0