#!/bin/bash
res=$(bin/HuaweiECtool/HuaweiECtool /mfg /enter)
flag='flag/requestupdatemcu'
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
	echo "工厂模式MCU升级完成，系统即将重启"
	#创建TAG，下次开机升级正式MCU
	touch $flag
	sleep 10
	reboot
	sleep 10
	exit 1
fi

#工厂模式打开，检测是否刷过工厂模式MCU，升级正式MCU
if [ -f $flag ]; then
	echo  "开始升级商用MCU"
	bash bin/MCU/PanguX_ECLESS_MCU_software_0501014481_V1011_0170_Update.sh 1
	if [[ $? != '0' ]] 
	then
		echo "升级错误"
		exit 1
	fi
	echo "升级商用MCU成功，系统即将重启"
	rm -rf $flag
	sleep 10
	reboot
	sleep 10
	exit 1
fi

touch /run/pass/$(basename "$0").pass

exit 0

