#!/bin/bash
pname=memtester
ptime=1800
pkill $pname

nohup bin/memtester/memtester 500M 10 > /dev/null 2>&1 &





sleep 2
if pgrep $pname > /dev/null; then
	echo "$p启动成功,$ptime秒后退出"
else
	echo "$p启动失败"
	exit 1
fi

sleep $ptime;pkill $pname >/dev/null;echo "$pname老化完成"

touch pass/$(basename "$0").pass
exit 0