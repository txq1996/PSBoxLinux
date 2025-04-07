#!/bin/bash
CheckDVDNum=1
Pass=-1
#FindNum=`find /media/ -maxdepth 3 -name 'setup.exe' | wc -l`
FindNum=$(find /media/ -maxdepth 3 -name '览峰泰山L-DTP40A 用户手册.pdf' | wc -l)

if ((FindNum >= CheckDVDNum)); then
	echo DVD检测通过；找到DVD数量:$FindNum / $CheckDVDNum
	Pass=0
else 
	echo DVD检测失败；找到DVD数量:$FindNum / $CheckDVDNum
fi

find /media/ -maxdepth 3 -name '览峰泰山L-DTP40A 用户手册.pdf'
exit $Pass
