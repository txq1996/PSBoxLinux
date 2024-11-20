#!/bin/bash
total=5
count=0

while :; do

	SECONDS_LEFT=10
	echo "$SECONDS_LEFT秒后开始[$((count + 1))/$total]次S3测试"
	sleep $SECONDS_LEFT

	res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /enter)
	echo "进入cold boot 模式[$res]"
	if [[ $res != 'pass' ]] 
	then
		exit 1
	fi
	sleep 0.3

	res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /mode)
	echo "检查cold boot 模式[$res]"
	if [[ $res != 'test mode' ]] 
	then
		exit 1
	fi
	sleep 0.3

	res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /s3time:60)
	echo "设置休眠时间60秒[$res]"
	if [[ $res != 'pass' ]] 
	then
		exit 1
	fi
	sleep 0.3

	res=$(bin/HuaweiECtool/HuaweiECtool  /coldboot /get_time)
	echo "查询设置的休眠时间[$res]"
	if [[ $res != '60' ]] 
	then
		exit 1
	fi

	sleep 3

	systemctl suspend

	count=$((count + 1))
	if ((count >= total)); then
		break
	fi
done


res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /exit)
echo "退出cold boot 模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi



touch pass/$(basename "$0").pass
exit 0