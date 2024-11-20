#!/bin/bash
pname=ffplay
ptime=300
pkill $pname

if [ ! -f "TestVideo.mp4" ]; then
	echo  "视频文件不存在"
	exit 1
fi

#启动UFS测试
(
    touch /run/runffplay
    while true; do
        if [ ! -f "/run/runffplay" ]; then
	        break
        fi
        ffplay -vcodec h264 -autoexit "TestVideo.mp4" > /dev/null 2>&1 > /dev/null
    done
) &


sleep 2
if pgrep $pname > /dev/null; then
	echo "$p启动成功,$ptime秒后退出"
else
	echo "$p启动失败"
	exit 1
fi

sleep $ptime
rm -rf /run/runffplay
pkill $pname >/dev/null
echo "$pname老化完成"

touch pass/$(basename "$0").pass
exit 0

