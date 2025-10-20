#!/bin/bash
bash sh/sysinfo.sh > Current.info

if [ ! -f "First.info" ]; then
	echo "未找到首件信息"
fi


diff --strip-trailing-cr First.info Current.info -U 0 -B  > info.diff
pass=$?
cat info.diff | sed 's/First.info/首件信息/; s/Current.info/当前信息2/'
exit $pass