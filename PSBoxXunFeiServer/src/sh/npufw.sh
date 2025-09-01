#!/bin/bash
echo "开始检测MCU"
npu-smi upgrade -b mcu -i 0
if [[ $(npu-smi upgrade -b mcu -i 0) =~ '24.6.3' ]]; then
	echo "NPU 0 检测通过"
else
	echo "NPU 0 MCU检测失败，开始升级MCU"
	[ -f NPUMCU_UPGRADE_FLAG0 ] && [ $((`date +%s`-`stat -c %Y NPUMCU_UPGRADE_FLAG0`)) -lt 300 ] && echo "不允许在300秒内重复升级MCU" && exit 255; 
	npu-smi upgrade -t mcu -i 0 -f Ascend-hdk-310p-mcu_24.6.3.hpm
	npu-smi upgrade -a mcu -i 0
	sleep 35
	npu-smi upgrade -b mcu -i 0
	echo 0 >  NPUMCU_UPGRADE_FLAG0	
	if [[ $(npu-smi upgrade -b mcu -i 0) =~ '24.6.3' ]]; then
		echo "NPU 0 检测通过"
	else
		echo "NPU 0 MCU检测失败"
		exit -1
	fi
fi
npu-smi upgrade -b mcu -i 64
if [[ $(npu-smi upgrade -b mcu -i 64) =~ '24.6.3' ]]; then
	echo "NPU 64 检测通过"
else
	echo "NPU 64 MCU检测失败，开始升级MCU"
	[ -f NPUMCU_UPGRADE_FLAG64 ] && [ $((`date +%s`-`stat -c %Y NPUMCU_UPGRADE_FLAG64`)) -lt 300 ] && echo "不允许在300秒内重复升级MCU" && exit 255; 
	npu-smi upgrade -t mcu -i 64 -f Ascend-hdk-310p-mcu_24.6.3.hpm
	npu-smi upgrade -a mcu -i 64
	sleep 35
	npu-smi upgrade -b mcu -i 64
	echo 0 > NPUMCU_UPGRADE_FLAG64
	if [[ $(npu-smi upgrade -b mcu -i 64) =~ '24.6.3' ]]; then
		echo "NPU 64 检测通过"
	else
		echo "NPU 64 MCU检测失败"
		exit -1
	fi
fi

echo "开始检测固件"
/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --component -1 --version
if [ $(/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --component -1 --version | grep '7.7.0.1.231' | wc -l) -eq 24 ]; then
	echo "NPU 固件 检测通过"
else
	echo "$ver"
	echo "NPU 固件 检测失败，开始升级固件"
	./Ascend-hdk-310p-npu-firmware_7.7.0.1.231.run --check
	if [ $? -ne 0 ]; then
		echo "固件Check失败"
		exit 1
	fi
	./Ascend-hdk-310p-npu-firmware_7.7.0.1.231.run --upgrade
	if [ $? -ne 0 ]; then
		echo "固件升级失败"
		exit 1
	fi
	echo "固件升级完成，开始复检固件版本"
	/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --component -1 --version

	if [ $(/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --component -1 --version | grep '7.7.0.1.231' | wc -l) -eq 24 ]; then
		echo "NPU 固件 检测通过"
	else
		echo "NPU 固件 检测失败"
	fi
fi





echo "开始检测驱动"
/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --system_version
if [ $(/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --system_version | grep '25.0.rc1.1' | wc -l) -eq 8 ]; then
	echo "NPU 驱动 检测通过"
else
	echo "$ver"
	echo "NPU 驱动 检测失败，开始升级驱动"
	./Ascend-hdk-310p-npu-driver_25.0.rc1.1_linux-aarch64.run --check
	if [ $? -ne 0 ]; then
		echo "驱动 Check失败"
		exit 1
	fi
	./Ascend-hdk-310p-npu-driver_25.0.rc1.1_linux-aarch64.run --upgrade
	if [ $? -ne 0 ]; then
		echo "驱动升级失败"
		exit 1
	fi
	echo "驱动升级完成，开始复检驱动版本"
	/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --system_version
	if [ $(/usr/local/Ascend/driver/tools/upgrade-tool --device_index -1 --system_version | grep '25.0.rc1.1' | wc -l) -eq 8 ]; then
		echo "NPU 驱动 检测通过"
	else
		echo "NPU 驱动 检测失败"
	fi
fi

