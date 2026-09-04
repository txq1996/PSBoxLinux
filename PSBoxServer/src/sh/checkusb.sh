#!/bin/bash
CheckUSBNum=2
Pass=-1
FindNum=`find /media/ /run/media -maxdepth 3 -name 'A2D8A6E2-1A3A-896A-14A2-62DA54DAEB89' | wc -l`

if ((FindNum >= CheckUSBNum)); then
	echo USB检测通过；找到USB数量:$FindNum / $CheckUSBNum
	Pass=0
else 
	echo USB检测失败；找到USB数量:$FindNum / $CheckUSBNum
fi

find /media/ /run/media -maxdepth 3 -name 'A2D8A6E2-1A3A-896A-14A2-62DA54DAEB89'
exit $Pass
