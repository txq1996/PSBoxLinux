#!/bin/bash
# 老化4H自动关机(由主界面"老化4H自动关机"按钮启动，无需参数)
# 流程: 每秒轮询稳定性测试进程存活和CPU温度
#       4H到达 -> 上传测试记录(失败重试3次) -> shutdown -h +1 延迟关机，脚本立即返回结果
#       稳定性测试异常退出 / CPU高温持续超阈值 -> 停止稳定性测试 -> shutdown -h +1 延迟关机
#       首次启动时稳定性测试未运行 -> 直接失败，不关机
#       脚本提前退出: 上传成功返回0，上传失败或老化异常返回1，主程序据此更新按钮颜色
# 结果写入 AgingResult，下次开机由主程序显示；环境变量 AGING_TEST=1 时不真正关机

TOTAL_SEC=14400
WARN_TEMP=90
HIGH_SEC=180

RESULT_FILE=AgingResult

# 延迟关机: 立即返回主程序更新按钮状态，1分钟后关机
schedule_shutdown() {
    if [[ "$AGING_TEST" == "1" ]]; then
        echo "[AGING_TEST] 测试模式，跳过关机"
    else
        echo "将在1分钟后自动关机"
        shutdown -h +1
    fi
}

echo "RUNNING:$(date '+%Y-%m-%d %H:%M:%S')" > $RESULT_FILE

# 首次启动检查: 稳定性测试未运行则直接失败，不关机
if ! bash sh/checkstress.sh > /tmp/psbox-aging-checkstress 2>&1; then
    cat /tmp/psbox-aging-checkstress
    msg="老化失败:稳定性测试未启动"
    echo "$msg"
    echo "FAIL:$msg $(date '+%Y-%m-%d %H:%M:%S')" > $RESULT_FILE
    exit 1
fi

echo "老化监控开始，时长$((TOTAL_SEC/3600))小时，高温阈值${WARN_TEMP}℃，高温持续${HIGH_SEC}秒"
START_TS=$(date +%s)
HIGH_COUNT=0
while :; do
    NOW=$(date +%s)
    REMAIN=$((TOTAL_SEC - NOW + START_TS))
    if (( REMAIN <= 0 )); then
        break
    fi

    # 轮询老化进程是否异常退出
    if ! bash sh/checkstress.sh > /tmp/psbox-aging-checkstress 2>&1; then
        cat /tmp/psbox-aging-checkstress
        msg="老化失败:稳定性测试异常退出"
        echo "$msg"
        echo "FAIL:$msg $(date '+%Y-%m-%d %H:%M:%S')" > $RESULT_FILE
        echo "老化失败，停止稳定性测试"
        sh sh/stopstress.sh
        schedule_shutdown
        exit 1
    fi

    # 高温检测，温度由主程序每秒刷新到/tmp/psboxcpucoretemp
    if [[ -f /tmp/psboxcpucoretemp ]]; then
        TEMP=$(cat /tmp/psboxcpucoretemp 2>/dev/null)
        if [[ "$TEMP" =~ ^[0-9]+$ ]] && (( TEMP > WARN_TEMP )); then
            HIGH_COUNT=$((HIGH_COUNT + 1))
            if (( HIGH_COUNT % 30 == 0 )); then
                echo "CPU高温告警:${TEMP}℃，已持续${HIGH_COUNT}秒"
            fi
            if (( HIGH_COUNT >= HIGH_SEC )); then
                msg="老化失败:CPU高温${TEMP}℃持续${HIGH_SEC}秒"
                echo "$msg"
                echo "FAIL:$msg $(date '+%Y-%m-%d %H:%M:%S')" > $RESULT_FILE
                echo "老化失败，停止稳定性测试"
                sh sh/stopstress.sh
                schedule_shutdown
                exit 1
            fi
        else
            HIGH_COUNT=0
        fi
    fi

    # 每分钟输出一次剩余时间
    if (( REMAIN % 60 == 0 )); then
        echo "老化测试中，剩余$((REMAIN/3600))h$(((REMAIN%3600)/60))m"
    fi
    sleep 1
done



echo "老化测试时间到达，开始上传测试记录"

# 上传测试记录，失败重试3次
UPLOAD_OK=0
for i in 1 2 3; do
    echo "上传测试记录(第${i}次)"
    if bash sh/uploadlog.sh; then
        UPLOAD_OK=1
        break
    fi
    sleep 10
done

if (( UPLOAD_OK == 1 )); then
    echo "PASS:老化4H测试通过 $(date '+%Y-%m-%d %H:%M:%S')" > $RESULT_FILE
else
    echo "FAIL:老化4H测试通过但测试记录上传失败(已重试3次) $(date '+%Y-%m-%d %H:%M:%S')" > $RESULT_FILE
    echo "测试记录上传失败(已重试3次)"
fi

schedule_shutdown
if (( UPLOAD_OK == 1 )); then
    exit 0
else
    exit 1
fi
