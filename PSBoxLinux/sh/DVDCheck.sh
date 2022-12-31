#!/bin/sh
CheckDVDNum=1
Pass=-1
FindNum=`find /media/ -maxdepth 3 -name 'DVD根目录文件，请修改为DVD根目录校验文件名' | wc -l`

if ((FindNum >= CheckDVDNum)); then
	echo DVD检测通过；找到DVD数量:$FindNum / $CheckDVDNum
	Pass=0
else 
	echo DVD检测失败；找到DVD数量:$FindNum / $CheckDVDNum
fi

find /media/ -maxdepth 3 -name 'DVD根目录文件，请修改为DVD根目录校验文件名'
exit $Pass
