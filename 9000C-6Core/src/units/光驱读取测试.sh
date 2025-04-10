#!/bin/bash
CheckDVDNum=1
Pass=-1


if [ ! -f '/dev/sr0' ]; then
	echo "没有检测到光驱设备，取消读取测试"
	Pass=0
else
	echo "检测到光驱设备，开始读取测试"
	FindNum=$(find /media/ -maxdepth 3 -name '览峰泰山L-DTP40A 用户手册.pdf' | wc -l)

	if ((FindNum >= CheckDVDNum)); then
		echo DVD检测通过；找到DVD数量:$FindNum / $CheckDVDNum
		Pass=0
	else 
		echo DVD检测失败；找到DVD数量:$FindNum / $CheckDVDNum
	fi
	find /media/ -maxdepth 3 -name '览峰泰山L-DTP40A 用户手册.pdf'
fi



touch pass/$(basename "$0").pass
exit $Pass

