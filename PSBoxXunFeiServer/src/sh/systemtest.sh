#!/bin/bash


while :; do
    ntpdate 10.1.1.200 && break
    echo "无法连接到测试服务器"
    sleep 5
done

hwclock --systohc
HCSEC=$(hwclock --show | awk -F '.' '{print $1}' | xargs -I {} date -d "{}" +%s)
SYSSEC=$(date +%s)
DIFF=$(( SYSSEC > HCSEC ? SYSSEC - HCSEC : HCSEC - SYSSEC ))

if [ "$DIFF" -gt 3 ]; then
    echo "ERROR: BIOS时间和系统时间相差 ${DIFF} 秒（超过3秒）" 
    exit 1
else
    echo "时间检查通过：差值 = ${DIFF} 秒"
fi


testname=系统交换分区大小检查
result=$(free  | grep Swap | awk '{ print $2 }')

echo "开始:$testname"
echo -e $result | grep '67108800' 
if [[ $? -eq 0 ]]; then
	echo "$testname成功"
else
	echo -e $result 
	exit -1
fi

testname=容器环境
result=$(docker -v)

echo "开始:$testname"
echo -e $result | grep '18.09.0' 
if [[ $? -eq 0 ]]; then
	echo "$testname成功"
else
	echo -e $result 
	exit -1
fi



testname=分辨率检测
result=$(xrandr | grep '*')

echo "开始:$testname"
echo -e $result | grep '1920x1080' 
if [[ $? -eq 0 ]]; then
	echo "$testname成功"
else
	echo -e $result 
	exit -1
fi




exit 0