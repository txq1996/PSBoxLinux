#!/bin/bash
killall -q stress > /dev/null 2>&1
killall -q glxgears > /dev/null 2>&1
killall -q fio > /dev/null 2>&1

#stress 
#TEST CPU thread
CPU=$(cat /proc/cpuinfo|grep 'processor'|wc -l|xargs echo -n)
#TEST RAM (SUM-5)GB
RAM=$(cat /proc/meminfo | grep MemTotal | awk '{print int(($2/1024/1024)-5)}')
#TEST CPU RAM
stress -c $CPU --vm $RAM --vm-bytes 1G >> TestLog/stress.log &

#glxgears
#TEST GPU 
glxgears >> TestLog/glxgears.log &

