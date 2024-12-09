#!/bin/bash
SN=$(cat SN)
SNINFO=$(cat SNINFO)

rm -rf ScreentShot.png 
rm -rf testlog.zip



zip testlog.zip Logs.log || exit 1

code=$(curl -s  -o /dev/ref -w "%{http_code}" -X "POST" "http://10.1.1.200:5010/api/testlog/uploadfile?KEY=652605571&SN=$SN" -H "accept: */*" -H "Content-Type: multipart/form-data" -F "File=@testlog.zip;type=application/zip")


if [[ $code  != '200' ]] 
then
	cat /tmp/ref
	echo "测试日志上传失败"
	rm -rf ScreentShot.png 
	rm -rf testlog.zip

	exit 1
fi

rm -rf ScreentShot.png 
rm -rf testlog.zip

echo "测试日志上传成功"
touch pass/$(basename "$0").pass
exit 0