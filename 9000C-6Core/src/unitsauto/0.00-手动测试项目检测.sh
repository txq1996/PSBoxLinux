#!/bin/bash

WhiteList="读取主机SN.sh;更新程序.sh;关闭蜂鸣器.sh;清除测试数据.sh;生成首件信息.sh"

for test in $(find units | grep  ".sh" | sed 's/units\///g')
do
	if [[ "$WhiteList" =~ "$test" ]]; then
		continue
	fi
	if [ ! -f "pass/$test.pass" ] && [ ! -f "/run/pass/$test.pass" ]; then
		echo "测试 $test 未完成"
		exit 1
	fi
	
done

touch pass/$(basename "$0").pass
exit 0
