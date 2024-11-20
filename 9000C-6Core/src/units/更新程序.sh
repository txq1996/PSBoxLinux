#!/bin/bash
rm -rf update.zip 

code=$(curl -s -o update.zip -w "%{http_code}" -X 'GET' "http://10.1.1.200:8080/chfs/shared/SHARE/Release/Linux/9000C/9000C6Core.zip?download=1" -H 'accept: */*')
if [[ $code  != '200' ]] 
then
	echo "更新失败"
	cat update.zip
	exit 1
fi


unzip -O utf8 -o update.zip 
rm -rf update.zip 

touch pass/$(basename "$0").pass
echo "更新成功，程序即将重启"
sleep 5
pkill python3
exit 0