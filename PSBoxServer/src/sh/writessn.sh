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

NeddWrite=0
SS=$SN

#TODO  SP="国内版HuaKun DT618C B1；海外版HuaKun AT600W (DT)"

SP="HuaKun DT618C B1"
npu-smi info | grep A2G4 && SP="HuaKun AT600W (DT)"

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
send "5\r"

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
send "$SN\r"

expect "Press Enter to continue..."
send "\r"

expect "Please select (1-5):"
send "5\r"

expect "Please select (1-3)"
send "3\r"

expect eof
EOF


#返回测试软件目录
cd $path