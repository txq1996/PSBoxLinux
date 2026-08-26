#!/bin/bash

SN=$(cat SN)
path=$(pwd)

mount -o rw,remount /boot/efi

#判断是否已经存在，存在则删除
if [ -f "/boot/efi/EFI/BOOT/DMI.bin" ]; then
	rm -rf /boot/efi/EFI/BOOT/DMI.bin
fi


#判断是否已经写入SN，已经写入则不在写入
SSN=$(dmidecode -s system-serial-number | xargs)
if [[ $SSN == $SN ]]
then
	echo "SN信息校验成功"

	#判断BIOS是否为9.30测试版
	BIOSVER=$(dmidecode -s bios-version | xargs)
	echo "当前BIOS版本:$BIOSVER"
	if [[ $BIOSVER != *"9.30"* ]]
	then
		echo "BIOS为正式版，无需升级"
		exit 0
	fi

	echo "BIOS为9.30测试版，开始升级1.51正式版BIOS"
	cd bin/PGM900
	bash ./PWHPC10051.sh silent
	if [ ! -f "/boot/efi/UEFI_EC.bin" ]; then
		echo "BIOS升级文件写入失败"
		cd $path
		exit 1
	fi
	echo "BIOS升级文件写入完成，10s后系统即将重启"
	cd $path
	sync
	sleep 10
	reboot
	sleep 10
	exit 0
fi

echo "SN信息校验失败，先升级BIOS再写入DMI信息"

cd bin/PGM900
bash ./PanguW930.sh silent
if [ ! -f "/boot/efi/UEFI_EC.bin" ]; then
	echo "BIOS升级文件写入失败"
	cd $path
	exit 1
fi
cd $path
echo "BIOS升级准备完成，开始写入DMI信息"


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
cd bin/PGM900
cat > "DMI.ini" << EOF
Type1_ProductName=$productModel
Type1_Manufacturer=IPASON
Type1_SerialNumber=$SN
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