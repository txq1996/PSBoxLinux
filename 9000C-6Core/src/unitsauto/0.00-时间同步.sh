#!/bin/bash


count=0
while :; do
    ntpdate 10.1.1.200 && break
    echo "无法连接到服务器"
    count=$((count + 1))
    if ((count >= 6)); then
		exit 1
	fi
    sleep 5
done

touch /run/pass/$(basename "$0").pass
exit 0