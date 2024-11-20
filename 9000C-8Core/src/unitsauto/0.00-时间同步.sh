#!/bin/bash
# 设置NTP服务器地址


while :; do
    ntpdate 10.1.1.200 && break
    echo "无法连接到服务器"
    sleep 5
done

touch /run/pass/$(basename "$0").pass
exit 0