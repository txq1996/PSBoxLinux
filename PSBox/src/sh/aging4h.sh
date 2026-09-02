#!/bin/bash
# 老化4H自动关机(由主界面"老化4H自动关机"按钮启动，无需参数)
# 流程: 每秒轮询稳定性测试进程存活和CPU温度
#       4H到达 -> 检查测试项通过状态 -> 上传测试记录(失败重试3次) -> 延迟确认后关机(可取消)
#       稳定性测试异常退出 / CPU高温持续超阈值 -> 停止稳定性测试 -> 延迟确认后关机(可取消)
#       首次启动时稳定性测试未运行 -> 直接失败，不关机
# 结果写入 AgingResult，下次开机由主程序显示；环境变量 AGING_TEST=1 时不真正关机

TOTAL_SEC=14400
WARN_TEMP=90
HIGH_SEC=180
# 需检查通过状态的测试项按钮名，由主程序老化按钮启动时写入AgingCheckList
CHECK_LIST="BTN_CheckBiosVer,BTN_CHECKINFO2"
if [[ -f AgingCheckList ]]; then
    CHECK_LIST=$(cat AgingCheckList)
fi
RESULT_FILE=AgingResult

do_poweroff() {
    if [[ "$AGING_TEST" == "1" ]]; then
        echo "[AGING_TEST] 测试模式，跳过关机"
    else
        sync
        poweroff
    fi
}

# 延迟确认关机: 30秒内点击[取消]则不关机(返回1)，确定或超时则关机(返回0)
confirm_shutdown() {
    timeout 30 zenity --question --title "老化测试" --width 420 --height 160 \
        --text "$1" 2>/dev/null
    local rc=$?
    if [[ $rc -eq 1 ]]; then
        echo "已取消自动关机，请人工处理"
        return 1
    fi
    # 0=用户确定关机 124=30秒超时自动关机 127=zenity不可用自动关机
    return 0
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
        if confirm_shutdown "老化失败：稳定性测试异常退出
将在30秒后自动关机，点击[取消]则不关机"; then
            echo "老化失败，关机"
            do_poweroff
        fi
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
                if confirm_shutdown "老化失败：CPU高温${TEMP}℃持续${HIGH_SEC}秒
将在30秒后自动关机，点击[取消]则不关机"; then
                    echo "老化失败，关机"
                    do_poweroff
                fi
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

echo "老化测试时间到达，检查测试项通过状态"

# 检查测试项通过状态(与上传测试日志按钮检查相同，读取主程序每秒保存的TestState.json)
check_testitems() {
    if [[ ! -f TestState.json ]]; then
        echo "测试状态文件TestState.json不存在，无法确认测试项结果"
        return 1
    fi
    local fail=0
    if [[ -n "$CHECK_LIST" ]]; then
        IFS=',' read -ra ITEMS <<< "$CHECK_LIST"
        for item in "${ITEMS[@]}"; do
            bg=$(jq -r --arg k "$item" '.[$k].bg // ""' TestState.json)
            if [[ "$bg" != "green" ]]; then
                echo "测试项未通过:$item"
                fail=1
            fi
        done
    fi
    return $fail
}

if ! check_testitems; then
    msg="老化失败:存在未通过测试项"
    echo "$msg"
    echo "FAIL:$msg $(date '+%Y-%m-%d %H:%M:%S')" > $RESULT_FILE
    echo "老化失败，停止稳定性测试"
    sh sh/stopstress.sh
    if confirm_shutdown "老化失败：存在未通过测试项
将在30秒后自动关机，点击[取消]则不关机"; then
        echo "老化失败，关机"
        do_poweroff
    fi
    exit 1
fi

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
    UPLOAD_TEXT="老化测试完成，测试记录上传成功
将在30秒后自动关机，点击[取消]则不关机"
else
    echo "FAIL:老化4H测试通过但测试记录上传失败(已重试3次) $(date '+%Y-%m-%d %H:%M:%S')" > $RESULT_FILE
    UPLOAD_TEXT="老化测试完成，但测试记录上传失败(已重试3次)
将在30秒后自动关机，点击[取消]则不关机"
    echo "测试记录上传失败(已重试3次)"
fi

if confirm_shutdown "$UPLOAD_TEXT"; then
    echo "老化测试完成，关机"
    do_poweroff
fi
exit 0
