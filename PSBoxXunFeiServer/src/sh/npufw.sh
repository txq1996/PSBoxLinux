#!/bin/bash
echo "开始检测固件版本"
/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --component -1 --version  > /tmp/npufwresult
cat /tmp/npufwresult

num=$(cat /tmp/npufwresult | grep '7.7.0.1.231' | wc -l)
if [ $num -ne 24 ]; then
	echo "FW版本校验失败，开始固件升级流程"
else
	echo "FW版本校验成功 数量:$num 无需升级"
	exit 0
fi

fw=$(find /home -maxdepth 3 -type f 2>/dev/null | grep 'npu-firmware' | head -n 1)

if [ -z "$fw" ] ;then
	fw=/home/drivers-300IDuo/Ascend-hdk-310p-npu-firmware_7.7.0.1.231.run
fi


if [ ! -f "$fw" ]; then
	fw=$(pwd)/Ascend-hdk-310p-npu-firmware_7.7.0.1.231.run
fi


echo "fw: $fw"
chmod +x "$fw"

echo "开始卸载固件"
"$fw" --uninstall
if [ $? -ne 0 ]; then
	echo "固件卸载失败"
	exit 1
fi

echo "开始安装固件"
"$fw" --full --quiet

if [ $? -ne 0 ]; then
	echo "固件安装失败"
	exit 1
fi
echo "固件安装成功"
echo "开始检测固件版本"
/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --component -1 --version  > /tmp/npufwresult
cat /tmp/npufwresult
num=$(cat /tmp/npufwresult | grep '7.7.0.1.231' | wc -l)
if [ $num -ne 24 ]; then
	echo "FW版本校验失败，可能需要重启生效，系统即将重启"
	awk -F. '{print $1}' /proc/uptime > TestLog/BurnInLog/$(date +%Y%m%d%H%M%S)
	touch FlagRecordBurnInTime
	sync
	sleep 5
	reboot
	exit 1
fi

