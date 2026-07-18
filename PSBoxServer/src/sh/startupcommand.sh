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
pkill -9 stress > /dev/null 2>&1
pkill -9 stress-ng > /dev/null 2>&1
pkill -9 glxgears > /dev/null 2>&1
pkill -9 memtester > /dev/null 2>&1
pkill -9 fio > /dev/null 2>&1