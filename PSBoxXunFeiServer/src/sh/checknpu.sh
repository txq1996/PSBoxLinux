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
exit $Pass