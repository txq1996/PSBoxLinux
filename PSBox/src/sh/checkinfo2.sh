
#!/bin/bash

if [ ! -f "First.info" ]; then
	echo "未找到首件信息"
	exit 1
fi

if [ ! -f "Current.info" ]; then
	bash sh/sysinfo.sh > Current.info

fi


PASS=0

CheckList=("系统")
for Check in "${CheckList[@]}"
do
	First=$(cat First.info | grep "$Check")
	Current=$(cat Current.info | grep "$Check")
	echo "首件:$First"
	echo "当前:$Current"
	if [ "$First" = "$Current" ]; then
		echo "$Check核对PASS"
	else
		echo "$Check核对FAIL"
		PASS=1
	fi
done



exit $PASS