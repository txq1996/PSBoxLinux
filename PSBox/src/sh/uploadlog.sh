#!/bin/bash
mkdir -p Upload
cd Upload || exit 1
rm -rf *
scrot ScreentShot.png || exit 1
cd ..
rm -rf Upload.zip
zip Upload.zip Upload/ -r || exit 1
curl -X "POST" "http://10.1.1.200:5010/api/testlog/uploadfile?KEY=652605571&SN=$1" -H "accept: */*" -H "Content-Type: multipart/form-data" -F "File=@Upload.zip;type=application/zip"
