#!/bin/bash
total=2
flag="flag/cold-reboot-count"




if [ ! -f "$flag" ]; then
	echo "1" > "$flag"
fi

count=$(cat $flag)
if [ $count -le $total ]; then
	# 倒计时总秒数
	SECONDS_LEFT=10
	echo "开始第[$count/$total]次cold reboot"

res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /enter)
echo "进入cold boot 模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi



res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /mode)
echo "检查cold boot 模式[$res]"
if [[ $res != 'test mode' ]] 
then
	exit 1
fi


res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /coldboottime:60)
echo "设置重启时间[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi

res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /get_time)
echo "查询重启时间[$res]"
if [[ $res != '60' ]] 
then
	exit 1
fi


	sleep $SECONDS_LEFT
	echo $((count + 1)) > "$flag"
	sync
	shutdown -h now
	sleep 1000
	exit 0

fi


res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /exit)
echo "退出cold boot 模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi



touch pass/$(basename "$0").pass
exit 0



