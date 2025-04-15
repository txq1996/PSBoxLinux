#!/bin/bash

DEVICES=$(dmesg | grep ttyS | awk '{print "/dev/"$4}')

if [ -z "$DEVICES" ]; then
    zenity --error --text="没有检测到串口设备！"
    exit 1
fi

PIDS=()
for tty in $DEVICES; do
    (
        echo "$tty:开始循环发送数据"
        while true; do
            echo "Test Data" > "$tty" 2>/dev/null
            sleep 0.02
        done
    ) &
    PIDS+=($!)
done

(zenity --question --text="请检查串口灯是否正常?" --width=300 --height=120 --ok-label="正常" --cancel-label="异常" ) 2>/dev/null 

EXIT_STATUS=$?
for pid in ${PIDS[@]}; do
    kill $pid
done

exit $EXIT_STATUS