#!/bin/bash
res=$(bin/HuaweiECtool/HuaweiECtool /pd /enter)
echo  "进入PD测试模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi


power=$(bin/HuaweiECtool/HuaweiECtool /pd /get_battery_volt | awk -F ':' '{print $2}')
echo  "Volt:$power"

if [[ "$power" -le "2750" ]]; then
	echo "纽扣电池电压低于2.75V，需要更换纽扣电池"
	exit 1
fi



res=$(bin/HuaweiECtool/HuaweiECtool /pd /exit)
echo "退出PD测试模式[$res]; "
if [[ $res != 'pass' ]] 
then
	exit 1
fi

#if ((power < 3000)); then
#	exit 1
#fi

touch pass/$(basename "$0").pass
exit 0