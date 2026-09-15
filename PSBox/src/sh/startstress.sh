#!/bin/bash
killall -q stress-ng > /dev/null 2>&1
killall -q glxgears > /dev/null 2>&1
killall -q fio > /dev/null 2>&1

#stress-ng 
#TEST CPU thread
CPU=$(cat /proc/cpuinfo|grep 'processor'|wc -l|xargs echo -n)
#TEST RAM (SUM-5)GB
RAM=$(cat /proc/meminfo | grep MemTotal | awk '{print int(($2/1024/1024)-5)}')
#TEST CPU RAM
stress-ng --cpu $CPU > TestLog/stress.log &
echo "$!" > /run/stress.pid
memtester "${RAM}G"  > TestLog/memtester.log &
echo "$!" > /run/memtester.pid
#glxgears
#TEST GPU 
glxgears > TestLog/glxgears.log &
echo "$!" > /run/glxgears.pid
