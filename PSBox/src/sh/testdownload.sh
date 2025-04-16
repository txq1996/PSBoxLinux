#!/bin/bash
start_time=$(date +%s)
rm -rf 2GB
curl -# -o 2GB  http://10.1.1.200:8080/chfs/shared/SHARE/Release/Linux/TestFile/2GB?download=1 
if [[ $? -eq 0 ]]
then
	end_time=$(date +%s)
	echo "测试完成：用时：$(($end_time - $start_time))秒"
	rm -rf 2GB
	exit 0
else
	echo "测试失败：用时：$(($end_time - $start_time))秒"
	rm -rf 2GB
	exit 1
fi