#!/bin/bash
SN=$(cat SN)

code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES接口调用失败"
	exit 1
fi

XFSN=$(cat re | jq .xfLuckyNumber -r)
if [[ ! -z $XFSN ]]; then
	dmidecode -t1 | grep "Serial Number" | grep "$XFSN"
    if [[ $? -eq 0 ]]
    then
        echo "XFSN校验成功"
        exit 0
    else
       	echo "检测到讯飞SN,开始写入 $XFSN"
	    echo -e "1\n4\n$XFSN" | bin/OsTools-LA spi -s
	    echo "讯飞SN写入完成，需要重启生效"
        exit 1
    fi
else
    echo "未读取到讯飞SN"
    exit 1
fi