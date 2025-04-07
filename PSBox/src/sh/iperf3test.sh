#!/bin/bash
start_time=$(date +%s)
iperf3 -c 10.1.1.200 -R -n 2G
if [[ $? -eq 0 ]]
then
	end_time=$(date +%s)
	echo "测试完成：用时：$(($end_time - $start_time))秒"
	exit 0
else
	echo "测试失败：用时：$(($end_time - $start_time))秒"
	exit 1
fi