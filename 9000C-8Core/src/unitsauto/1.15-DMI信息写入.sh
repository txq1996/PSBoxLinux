#!/bin/bash

SN=$(cat SN)
path=$(pwd)

mount -o rw,remount /boot/efi

#判断是否已经存在，存在则删除
if [ -f "/boot/efi/EFI/BOOT/DMI.bin" ]; then
	rm -rf /boot/efi/EFI/BOOT/DMI.bin
fi


#判断是否已经写入SN，已经写入则不在写入
BSN=$(dmidecode -t1 | grep 'Serial Number' | awk -F ':' '{print $2}' | xargs)
if [[ $BSN == $SN ]] 
then
	echo "DMI信息校验成功"
	touch pass/$(basename "$0").pass
	exit 0
fi

echo "DMI信息校验失败，开始写入DMI信息"
#进入DMI文件目录，开始写入DMI信息
cd bin/DMI
cat > "DMI.ini" << EOF
Type1_ProductName=DQ100
Type1_SerialNumber=$SN
Type1_Manufacturer=IPASON
Type2_Product=DQ100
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