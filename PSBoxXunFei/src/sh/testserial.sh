#!/bin/bash
CHECKNUM=1 
PASS=0

#读取串口列表
for tty in $(find /dev/ -name 'ttyS*')
do
    #判断串口是否可用
	stty -F $tty  > /dev/null 2>&1
	if [[ $? -ne 0 ]]; then
        continue
    fi
    TOTAL=$(($TOTAL + 1))

    #stty -F $tty 115200 cs8 -cstopb -parenb
    TESTDATA=$(LC_ALL=C tr -dc 'A-Z0-9' < /dev/urandom | head -c 32)

    #启动子线程接收数据
    (grep -q --line-buffered -m1 $TESTDATA < $tty) &
    pid=$!
    #发送数据
    echo "串口$tty:开始发送数据:$TESTDATA"  
    sleep 0.1
    echo $TESTDATA > $tty
    sleep 0.1

    #判断是否超时
    if kill -0 $pid 2>/dev/null; then
        kill $pid
    fi
    #判断是否接收成功
    wait $pid
    if [[ $? -eq 0 ]]; then
        echo "串口$tty:测试通过"
        PASS=$(($PASS + 1))   
    else
        echo "串口$tty:测试失败"   
    fi
done

echo "通过:$PASS/总数:$TOTAL"

if(($PASS >= $CHECKNUM));then
	exit 0
else
    exit 1
fi