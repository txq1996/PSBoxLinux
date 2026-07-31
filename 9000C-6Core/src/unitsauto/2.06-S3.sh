#!/bin/bash
total=5
count=0

while :; do
	echo "5秒后开始[$((count + 1))/$total]次S3测试"
	sleep 5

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
	echo "开始S3"
	systemctl suspend
	echo "等待25秒..."
	sleep 25
	count=$((count + 1))
	echo "第$count次S3测试完成"
	if ((count >= total)); then
		break
	fi


done


res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /exit)
echo "测试结束,退出cold boot 模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi



touch pass/$(basename "$0").pass
exit 0