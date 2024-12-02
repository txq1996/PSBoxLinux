#!/bin/bash
#程序启动时调用
mkdir -p /run/pass
mkdir -p pass
mkdir -p info
mkdir -p flag
mkdir -p default
pkill stress > /dev/null
pkill memtester > /dev/null
pkill Run > /dev/null
pkill zenity > /dev/null
pkill bash > /dev/null