#!/bin/bash

echo "开始设置enp125s0f2网卡参数"
ethtool -s enp125s0f2 autoneg off speed 1000 duplex full
echo "enp125s0f2 开始PING 10.1.1.200"

while :; do
    if ping -I enp125s0f2 -c 1 -W 1 10.1.1.200 &>/dev/null; then
        echo "enp125s0f2 PING 10.1.1.200 PASS"
        break
    else
        echo "enp125s0f2 PING 10.1.1.200 FAIL 5秒后重试..."
        sleep 5
fi
done

echo "开始设置enp125s0f6网卡参数"
ethtool -s enp125s0f6 autoneg off speed 1000 duplex full
echo "enp125s0f6 开始PING 10.1.1.200"

while :; do
    if ping -I enp125s0f6 -c 1 -W 1 10.1.1.200 &>/dev/null; then
        echo "enp125s0f6 PING 10.1.1.200 PASS"
        break
    else
        echo "enp125s0f6 PING 10.1.1.200 FAIL 5秒后重试..."
        sleep 5
fi
done

exit 0