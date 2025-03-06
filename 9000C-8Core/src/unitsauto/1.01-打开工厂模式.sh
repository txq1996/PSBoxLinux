#!/bin/bash
res=$(bin/HuaweiECtool/HuaweiECtool /mfg /enter)
echo "进入MFG测试模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi




res=$(bin/HuaweiECtool/HuaweiECtool /mfg /getstatus)
echo "工厂模式[$res]"
if [[ $res != 'open' ]] 
then
	#工厂模式关闭,刷MCU固件，打开工厂模式
	bash bin/MCU/ECLESS_MCU_V9111_0170_Update.sh 1
	if [[ $? != '0' ]] 
	then
		echo "升级错误" 
		exit 1
	fi
	echo "工厂模式MCU升级完成"
	echo "HwBootOrder=0123" > /boot/efi/EFI/BOOT/HwBootOrder.ini
	if [[ $? != '0' ]] 
	then
		echo "启动顺序修改失败"
		exit 1
	fi
	echo "启动顺序修改成功,系统即将重启"
	sleep 10
	reboot
	sleep 10
	exit 1
fi

#检测是否是是工厂模式MCU，升级正式MCU
res=$(bin/HuaweiECtool/HuaweiECtool /ecver /ver | awk -F ':' '{print $2}')
if echo $res | grep -q "9."; then
	echo  "开始升级商用MCU"
	bash bin/MCU/PanguX_ECLESS_MCU_software_0501014481_V1011_0170_Update.sh 1
	if [[ $? != '0' ]] 
	then
		echo "升级错误"
		exit 1
	fi
	echo "升级商用MCU成功，系统即将重启"
	sleep 10
	reboot
	sleep 10
	exit 1
fi

touch /run/pass/$(basename "$0").pass

exit 0

