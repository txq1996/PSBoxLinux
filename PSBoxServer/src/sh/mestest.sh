#!/bin/bash
rm -rf /tmp/mestoken
code=$(curl --connect-timeout 5 -s -o /tmp/mestoken -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/token?KEY=652605571" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat /tmp/mestoken
	rm -rf /tmp/mestoken
	echo "测试服务器连接失败"
	exit 1
fi
echo "测试服务器连接成功"
exit 0