#!/bin/bash
killall -q stress > /dev/null 2>&1
killall -q glxgears > /dev/null 2>&1
killall -q fio > /dev/null 2>&1
killall -q ascend-dmi > /dev/null 2>&1
killall -q alan-dmi > /dev/null 2>&1

source /usr/local/npu/toolbox/set_env.sh
source /usr/local/npu/ascend-toolkit/set_env.sh
source /usr/local/Ascend/ascend-toolkit/set_env.sh 
source /usr/local/Ascend/toolbox/set_env.sh

#stress 
#TEST CPU thread
CPU=$(cat /proc/cpuinfo|grep 'processor'|wc -l|xargs echo -n)
#TEST RAM (SUM-5)GB
RAM=$(cat /proc/meminfo | grep MemTotal | awk '{print int(($2/1024/1024)-5)}')
#TEST CPU RAM
stress-ng -c $CPU 2>&1> TestLog/stress.log &
echo "$!" > /run/stress.pid
memtester "${RAM}G"  > TestLog/memtester.log &
echo "$!" > /run/memtester.pid
#glxgears
#TEST GPU 
glxgears > TestLog/glxgears.log &
echo "$!" > /run/glxgears.pid

if command -v ascend-dmi >/dev/null 2>&1;
then
	ascend-dmi -p --dur 604800 -q </dev/null >/dev/null 2>&1 &
	echo "$!" > /run/npu.pid
fi

if command -v alan-dmi >/dev/null 2>&1;
then
	alan-dmi -p --dur 604800 -q </dev/null >/dev/null 2>&1 &
	echo "$!" > /run/npu.pid
fi

