#!/bin/bash
Pass=0

npu-smi info >/tmp/npuresult

if [ $? -ne 0 ]; then
	cat /tmp/npuresult
	echo "命令执行失败"
	exit 1
fi


cat /tmp/npuresult
num=$(cat /tmp/npuresult | grep 310P3 | wc -l)
if [ $num -ne 4 ]; then
	echo "数量校验失败"
	exit 1
fi

echo "校验成功 数量:$num"




testname=昇腾算力卡驱动版本信息检查
result=$(npu-smi info -t board -i 0 | grep Version)

echo "开始:$testname"
echo -e $result | grep '25.0.rc1.1' 
if [[ $? -eq 0 ]]; then
	echo "$testname成功"
else
	echo "$testname失败"
	exit -1
fi
testname=昇腾算力卡固件版本信息检查
echo -e $result  | grep '7.7.0.1.231' 
if [[ $? -eq 0 ]]; then
	echo "$testname成功"
else
	echo "$testname失败"
	exit -1
fi


testname=昇腾算力卡MCU版本信息检查
echo "开始:$testname"
npu-smi upgrade -b mcu -i 0;npu-smi upgrade -b mcu -i 64
if [ $(npu-smi upgrade -b mcu -i 0;npu-smi upgrade -b mcu -i 64 | grep '24.6.3' | wc -l) -eq 2 ]; then
	echo "$testname成功"
else
	echo "$testname失败"
	exit -1
fi

exit $Pass