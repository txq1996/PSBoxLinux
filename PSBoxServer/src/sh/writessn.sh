#!/bin/bash
SN=$(cat SN)
path=$(pwd)

rm -rf re
code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi

HKSN=$(cat re | jq .uwipData -r | jq .hkLuckyNumber -r)

echo "开始读取MTM信息 "

mtm=$(cat SNINFO | jq -r .mtm || exit 1)
echo "MTM:$mtm"

code=$(curl -s -o MTMINFO -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/mtm?PN=$mtm" -H 'accept: */*')
MTMINFO=$(cat MTMINFO)
if [[ $code  != '200' ]] 
then
	echo "MTM信息读取错误"
	echo $MTMINFO
	rm -rf MTMINFO
	exit 1
fi

MTMINFO=$(cat MTMINFO)
echo "MTM信息读取成功，开始读取productModel"

#读取
SP=$(cat MTMINFO | jq .productModel -r)




#进入DMI文件目录，开始写入DMI信息
cd fru_info_change

expect <<EOF
set timeout 30

spawn ./fru_tool

expect "Please select (1-3)"
send "2\r"

expect "Please select (1-5)"
send "3\r"

expect "Please select field number"
send "0\r"

expect "Enter new value (max 255 chars):"
send "HUAKUN\r"

expect "Press Enter to continue..."
send "\r"

expect "Please select (1-5):"
send "5\r"

expect "Please select (1-3)"
send "3\r"

expect eof
EOF


expect <<EOF
set timeout 30

spawn ./fru_tool

expect "Please select (1-3)"
send "2\r"

expect "Please select (1-5)"
send "3\r"

expect "Please select field number"
send "1\r"

expect "Enter new value (max 255 chars):"
send "$SP\r"

expect "Press Enter to continue..."
send "\r"

expect "Please select (1-5):"
send "5\r"

expect "Please select (1-3)"
send "3\r"

expect eof
EOF


expect <<EOF
set timeout 30

spawn ./fru_tool

expect "Please select (1-3)"
send "2\r"

expect "Please select (1-5)"
send "3\r"

expect "Please select field number"
send "3\r"

expect "Enter new value (max 255 chars):"
send "1.0\r"

expect "Press Enter to continue..."
send "\r"

expect "Please select (1-5):"
send "5\r"

expect "Please select (1-3)"
send "3\r"

expect eof
EOF


expect <<EOF
set timeout 30

spawn ./fru_tool

expect "Please select (1-3)"
send "2\r"

expect "Please select (1-5)"
send "3\r"

expect "Please select field number"
send "4\r"

expect "Enter new value (max 255 chars):"
send "$HKSN\r"

expect "Press Enter to continue..."
send "\r"

expect "Please select (1-5):"
send "5\r"

expect "Please select (1-3)"
send "3\r"

expect eof
EOF


ipmitool raw 0x30 0x92 0xDB 0x07 0x00 0x5B 0x00 0x02 0x07 0x4C 0x69 0x71 0x43 0x6F 0x6F 0x6C

#返回测试软件目录
cd $path