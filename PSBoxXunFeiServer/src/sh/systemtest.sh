#!/bin/bash
Pass=0


testname=系统交换分区大小检查
result=$(free  | grep Swap | awk '{ print $2 }')

echo "开始:$testname"
echo -e $result | grep '67108800' 
if [[ $? -eq 0 ]]; then
	echo "$testname成功"
else
	echo -e $result 
	exit -1
fi

testname=容器环境
result=$(docker -v)

echo "开始:$testname"
echo -e $result | grep 'Docker version 18.09.0, build 04e31f2' 
if [[ $? -eq 0 ]]; then
	echo "$testname成功"
else
	echo -e $result 
	exit -1
fi



testname=分辨率检测
result=$(xrandr | grep '*')

echo "开始:$testname"
echo -e $result | grep '1920x1080' 
if [[ $? -eq 0 ]]; then
	echo "$testname成功"
else
	echo -e $result 
	exit -1
fi




exit $Pass