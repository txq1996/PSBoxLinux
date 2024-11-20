#!/bin/bash

total=3
count=0



res=$(bin/HuaweiECtool/HuaweiECtool /powerbutton /enter)
echo  "进入电源键测试模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi


while :; do
	res=$(bin/HuaweiECtool/HuaweiECtool /powerbutton /get_count)
	if ((res >= 1)); then
		count=$((count + 1))
	fi
	if ((count >= total)); then
		break
	fi
	(zenity --info --text="请按电源键，已完成[ $count / $total]" --timeout=2 --width=400 --height=200)  > /dev/null 2>&1
done


echo "测试完成: $count / $total"


res=$(bin/HuaweiECtool/HuaweiECtool /powerbutton /exit)
echo "退出电源键测试模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi


touch pass/$(basename "$0").pass
exit 0