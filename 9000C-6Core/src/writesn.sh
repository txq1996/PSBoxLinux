#!/bin/bash

chmod +x bin/HuaweiECtool/HuaweiECtool
chmod +x bin/DMI/DMI.out
chmod +x bin/MCU/*.sh

path=$(pwd)

TYPE1_SN=$(dmidecode -s system-serial-number | xargs)
TYPE11_SN=$(dmidecode -t 11 | awk -F ':' '/String 2/ {print $2}' | xargs)

echo "TYPE1 SN: [$TYPE1_SN]"
echo "TYPE11 String2: [$TYPE11_SN]"

#================================================
# TYPE1 SN正常（不包含N/A）
# 直接关闭工厂模式
#================================================
if [[ "$TYPE1_SN" != *"N/A"* && -n "$TYPE1_SN" ]]
then
	echo "TYPE1 SN有效，开始检查工厂模式"

	#检查工厂模式状态
	res=$(bin/HuaweiECtool/HuaweiECtool /mfg /getstatus)
	echo "工厂模式[$res]"

	#已经关闭
	if [[ "$res" != "open" ]]
	then
		echo "工厂模式已关闭，流程完成"
		exit 0
	fi

	echo "开始关闭工厂模式"

	#进入MFG模式
	res=$(bin/HuaweiECtool/HuaweiECtool /mfg /enter)
	echo "进入MFG测试模式[$res]"

	if [[ "$res" != "pass" ]]
	then
		echo "进入MFG模式失败"
		exit 1
	fi

	#关闭工厂模式
	res=$(bin/HuaweiECtool/HuaweiECtool /mfg /set:close)
	echo "关闭工厂模式[$res]"

	if [[ "$res" != "pass" ]]
	then
		echo "关闭工厂模式失败"
		exit 1
	fi

	#再次检查
	res=$(bin/HuaweiECtool/HuaweiECtool /mfg /getstatus)
	echo "工厂模式[$res]"

	if [[ "$res" == "open" ]]
	then
		echo "工厂模式关闭失败"
		exit 1
	fi

	#退出MFG模式
	res=$(bin/HuaweiECtool/HuaweiECtool /mfg /exit)
	echo "退出MFG测试模式[$res]"

	if [[ "$res" != "pass" ]]
	then
		echo "退出MFG模式失败"
		exit 1
	fi

	echo "流程执行成功"
	exit 0
fi

echo "TYPE1 SN无效，开始修复"

#================================================
# 尝试打开工厂模式
#================================================
res=$(bin/HuaweiECtool/HuaweiECtool /mfg /enter)
echo "进入MFG测试模式[$res]"

#检测工厂模式状态
res=$(bin/HuaweiECtool/HuaweiECtool /mfg /getstatus)
echo "工厂模式[$res]"

#如果工厂模式仍未打开
if [[ "$res" != "open" ]]
then
	echo "当前不是工厂MCU，开始升级工厂模式MCU"

	bash bin/MCU/ECLESS_MCU_V9131_0180_Update.sh 1

	if [[ $? != '0' ]]
	then
		echo "工厂模式MCU升级失败"
		exit 1
	fi

	echo "工厂模式MCU升级完成，系统即将重启"

	sync
	sleep 10
	reboot
	sleep 10
	exit 1
fi

echo "工厂模式已开启"

#================================================
# 检测当前MCU是否为工厂MCU
#================================================
ECVER=$(bin/HuaweiECtool/HuaweiECtool /ecver /ver | awk -F ':' '{print $2}' | xargs)

echo "当前EC版本[$ECVER]"

#如果当前还是工厂MCU（9.x）
if echo "$ECVER" | grep -q "^9\."
then
	echo "当前为工厂MCU，开始升级商用MCU"

	bash bin/MCU/ECLESS_MCU_V1211_0180_Update.sh 1

	if [[ $? != '0' ]]
	then
		echo "商用MCU升级失败"
		exit 1
	fi

	echo "商用MCU升级完成，系统即将重启"

	sync
	sleep 10
	reboot
	sleep 10
	exit 1
fi

echo "当前已经是商用MCU"

#================================================
# 读取TYPE11 String2作为SN
#================================================
NEW_SN=$(dmidecode -t 11 | awk -F ':' '/String 2/ {print $2}' | xargs)

if [[ -z "$NEW_SN" || "$NEW_SN" == *"N/A"* ]]
then
	echo "TYPE11 String2读取失败"
	exit 1
fi

echo "读取到SN[$NEW_SN]"
echo "开始写入TYPE1 SN"

mount -o rw,remount /boot/efi

#删除旧DMI文件
if [ -f "/boot/efi/EFI/BOOT/DMI.bin" ]
then
	rm -rf /boot/efi/EFI/BOOT/DMI.bin
fi


cd bin/DMI

cat > DMI.ini << EOF
Type1_SerialNumber=$NEW_SN
EOF

./DMI.out

if [ ! -f "DMI.bin" ]
then
	echo "DMI.bin生成失败"
	exit 1
fi

cp DMI.bin /boot/efi/EFI/BOOT/DMI.bin || exit 1

echo "DMI写入完成，系统即将重启"

cd "$path"

sync
sleep 10
reboot
sleep 10
exit 0