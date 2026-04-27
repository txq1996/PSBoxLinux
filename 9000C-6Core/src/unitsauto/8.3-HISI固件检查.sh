#!/bin/bash
res=$(dmidecode -t11 | grep 'String 6: '|awk -F 'String 6:' '{print $2}')

echo "本机:$res"


# 如果 $res 中既不包含 3.5.22.37，也不包含 3.5.22.32
#if [[ ! $res == *"3.5.22.37"* && ! $res == *"3.5.22.32"* ]] 
if [[ ! $res == *"3.5.22.32"* ]] 
then
    echo "未检测到指定版本，需要升级HISI固件"
    exit 1
fi
[ ! -d "/run/pass" ] && mkdir -p /run/pass
touch /run/pass/$(basename "$0").pass
exit 0