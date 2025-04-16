#!/bin/bash
CHECKNUM=AUTO
CHECKNUM=1 #校验一个，删除此行自动校验所有接口
PASS=0
DEVICES=$(dmesg | grep ttyS | awk '{print "/dev/"$4}')
TOTAL=$(dmesg | grep ttyS | awk '{print "/dev/"$4}' | wc -l)

if ((CHECKNUM=="AUTO")); then
	CHECKNUM=$TOTAL
fi

if [ -z "$DEVICES" ]; then
    zenity --error --text="没有检测到串口设备！"
    exit 1
fi


for tty in $DEVICES; do
    #stty -F $tty 115200 cs8 -cstopb -parenb
    TESTDATA=$(LC_ALL=C tr -dc 'A-Z0-9' < /dev/urandom | head -c 32)
    (grep -q --line-buffered -m1 $TESTDATA < $tty) &
    pid=$!
    echo "$tty:发送数据$TESTDATA"  
    sleep 0.1
    echo $TESTDATA > $tty
    sleep 0.1
    if kill -0 $pid 2>/dev/null; then
        kill $pid
    fi
    wait $pid
    if [[ $? -eq 0 ]]; then
        echo "$tty:测试通过"
        PASS=$(($PASS + 1))   
    else
        echo "$tty:测试失败"   
    fi
done
echo "通过$PASS/总数$TOTAL"
if(($PASS >= $CHECKNUM));then
	exit 0
else
    exit 1
fi