#!/bin/bash
Pass=0

npu-smi info >/tmp/npuresult

cat /tmp/npuresult
if [ $? -ne 0 ]; then
	cat /tmp/npuresult
	echo "命令执行失败"
	exit 1
fi


num=$(cat /tmp/npuresult | grep -E "910B4|A2G4" | wc -l)
if [ $num -ne 2 ]; then
	echo "数量校验失败"
	exit 1
fi

echo "校验成功 数量:$num"


result=$(npu-smi info -t board -i 1  | grep Version;npu-smi info -t board -i 2  | grep Version)
echo  $result
num=$(echo -e $result | grep -o '25.5.1'  | wc -l)
if [ $num -eq 2 ]; then
	echo "驱动校验成功"
else
	echo "驱动校验失败"
	exit -1
fi
num=$(echo -e $result | grep -o '7.8.0.6.201'  | wc -l)
if [ $num -eq 2 ]; then
	echo "固件校验成功"
else
	echo "固件校验失败"
	exit -1
fi




exit 0