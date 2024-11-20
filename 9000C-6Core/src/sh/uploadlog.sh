#!/bin/bash
rm -rf ScreentShot.png
rm -rf TestLog.zip
scrot ScreentShot.png || exit 1
zip TestLog.zip ScreentShot.png Logs.log  || exit 1
curl -X "POST" "http://10.1.1.200:5010/api/testlog/uploadfile?KEY=652605571&SN=$1" -H "accept: */*" -H "Content-Type: multipart/form-data" -F "File=@Upload.zip;type=application/zip" || exit 1
rm -rf ScreentShot.png
rm -rf Upload.zip
exit 0