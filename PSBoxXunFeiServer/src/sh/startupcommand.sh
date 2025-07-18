#!/bin/bash
mkdir -p TestLog
mkdir -p TestLog/BurnInLog
#存在FLAG测创建内存FLAG，删除FLAG
if [ -e FlagRecordBurnInTime ]; then
    touch /var/run/FlagRecordBurnInTime
    rm -rf FlagRecordBurnInTime
fi

#不存在内存FLAG测清空历史老化数据
if [ ! -e /var/run/FlagRecordBurnInTime ]; then
    rm -rf TestLog/BurnInLog/*
fi

rm -rf tmp-*
killall -q stress > /dev/null 2>&1
killall -q glxgears > /dev/null 2>&1
killall -q fio > /dev/null 2>&1

while true; do
    if systemctl is-active --quiet docker.service; then
        sleep 3
        docker stop $(docker ps -aq)
        break
    else
        sleep 3
    fi
done