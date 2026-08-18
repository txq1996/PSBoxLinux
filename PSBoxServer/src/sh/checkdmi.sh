#!/bin/bash

SN=$(cat SN)
path=$(pwd)

rm -rf re
code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code != '200' ]]
then
	cat re
	echo "MES SN验证失败"
fi

HKSN=$(cat re | jq .uwipData -r | jq .hkLuckyNumber -r)


echo "开始读取MTM信息 "

mtm=$(cat SNINFO | jq -r .mtm || exit 1)
echo "MTM:$mtm"

code=$(curl -s -o MTMINFO -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/mtm?PN=$mtm" -H 'accept: */*')
MTMINFO=$(cat MTMINFO)
if [[ $code != '200' ]]
then
	echo "MTM信息读取错误"
	echo $MTMINFO
	rm -rf MTMINFO
	exit 1
fi

PRODUCT_NAME=$(cat MTMINFO | jq .productModel -r)

echo "Product Name:$PRODUCT_NAME"
echo "HKSN:$HKSN"

# dmidecode system
echo "开始校验 dmidecode -t system"

SYSTEM_INFO=$(dmidecode -t system)

echo "$SYSTEM_INFO" | grep -q "Manufacturer:.*HUAKUN"
if [[ $? != 0 ]]
then
	echo "system Manufacturer校验失败"
	exit 1
fi

echo "$SYSTEM_INFO" | grep -q "Product Name:.*$PRODUCT_NAME"
if [[ $? != 0 ]]
then
	echo "system Product Name校验失败"
	exit 1
fi

echo "$SYSTEM_INFO" | grep -q "Version:.*1.0"
if [[ $? != 0 ]]
then
	echo "system Version校验失败"
	exit 1
fi

echo "$SYSTEM_INFO" | grep -q "Serial Number:.*$HKSN"
if [[ $? != 0 ]]
then
	echo "system Serial Number校验失败"
	exit 1
fi

echo "$SYSTEM_INFO" | grep -q "SKU Number:.*LiqCool"
if [[ $? != 0 ]]
then
	echo "system SKU Number校验失败"
	exit 1
fi

echo "dmidecode -t system 校验通过"


# dmidecode baseboard
echo "开始校验 dmidecode -t baseboard"

BASEBOARD_INFO=$(dmidecode -t baseboard)

echo "$BASEBOARD_INFO" | grep -q "Manufacturer:.*HUAKUN"
if [[ $? != 0 ]]
then
	echo "baseboard Manufacturer校验失败"
	exit 1
fi

echo "$BASEBOARD_INFO" | grep -q "Product Name:.*$PRODUCT_NAME"
if [[ $? != 0 ]]
then
	echo "baseboard Product Name校验失败"
	exit 1
fi

echo "$BASEBOARD_INFO" | grep -q "Version:.*1.0"
if [[ $? != 0 ]]
then
	echo "baseboard Version校验失败"
	exit 1
fi

echo "$BASEBOARD_INFO" | grep -q "Serial Number:.*$HKSN"
if [[ $? != 0 ]]
then
	echo "baseboard Serial Number校验失败"
	exit 1
fi

echo "dmidecode -t baseboard 校验通过"


# lshw system
echo "开始校验 lshw -c system"

LSHW_INFO=$(lshw -c system 2>/dev/null)

echo "$LSHW_INFO" | grep -q "vendor:.*HUAKUN"
if [[ $? != 0 ]]
then
	echo "lshw vendor校验失败"
	exit 1
fi

echo "$LSHW_INFO" | grep -q "product:.*$PRODUCT_NAME"
if [[ $? != 0 ]]
then
	echo "lshw product校验失败"
	exit 1
fi

echo "$LSHW_INFO" | grep -q "version:.*1.0"
if [[ $? != 0 ]]
then
	echo "lshw version校验失败"
	exit 1
fi

echo "$LSHW_INFO" | grep -q "serial:.*$HKSN"
if [[ $? != 0 ]]
then
	echo "lshw serial校验失败"
	exit 1
fi

echo "lshw -c system 校验通过"

echo "========================================"
echo "DMI信息全部校验通过"
echo "Manufacturer: HUAKUN"
echo "Product Name: $PRODUCT_NAME"
echo "Version: 1.0"
echo "Serial Number: $HKSN"
echo "SKU Number: LiqCool"
echo "========================================"

exit 0

