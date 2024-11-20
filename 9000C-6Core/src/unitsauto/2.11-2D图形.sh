#!/bin/bash
pname=Run
ptime=300
pkill $pname

cd bin/UnixBench
nohup ./Run graphics > /dev/null 2>&1 &

cd ..
cd ..

sleep 2
if pgrep $pname > /dev/null; then
	echo "$p启动成功,$ptime秒后退出"
else
	echo "$p启动失败"
	exit 1
fi

sleep $ptime
pkill $pname >/dev/null
sleep 1
pkill x11perf > /dev/null
echo "$pname老化完成"

touch pass/$(basename "$0").pass
exit 0