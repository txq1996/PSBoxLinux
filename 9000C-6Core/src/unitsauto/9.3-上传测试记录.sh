#!/bin/bash
SN=$(cat SN)
SNINFO=$(cat SNINFO)

rm -rf ScreentShot.png 
rm -rf testlog.zip

while :; do
    scrot ScreentShot.png && break
    echo "截图错误，等待5S"
    sleep 5
done

scrot ScreentShot.png || exit 1

zip testlog.zip Logs.log ScreentShot.png || exit 1

code=$(curl -s  -o /dev/null -w "%{http_code}" -X "POST" "http://10.1.1.200:5010/api/testlog/uploadfile?KEY=652605571&SN=$SN" -H "accept: */*" -H "Content-Type: multipart/form-data" -F "File=@testlog.zip;type=application/zip")


if [[ $code  != '200' ]] 
then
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