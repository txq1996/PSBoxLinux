#!/bin/bash
#程序启动时调用
mkdir -p /run/pass
mkdir -p pass
mkdir -p info
mkdir -p flag
mkdir -p default
pkill -9 stress > /dev/null
pkill -9 memtester > /dev/null
pkill -9 Run > /dev/null
pkill -9 zenity > /dev/null
pkill -9 bash > /dev/null
pkill -9 -f ukui-new-function-introduction > /dev/null

