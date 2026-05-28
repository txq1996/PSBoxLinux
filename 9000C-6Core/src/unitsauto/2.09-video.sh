#!/bin/bash
# 基础配置
pname="ffplay"
ptime=300
video_file="TestVideo.mp4"
flag_file="/run/runffplay"
# 重试配置
retry_max=5       # 最大重试次数
retry_sleep=2     # 每次重试间隔(秒)

# 清理旧进程
pkill "$pname" 2>/dev/null

# 校验视频文件
if [ ! -f "$video_file" ]; then
    echo "视频文件不存在"
    exit 1
fi

# 启动后台播放循环
(
    touch "$flag_file"
    while true; do
        [ ! -f "$flag_file" ] && break
        # 可自行加 -x 宽 -y 高 设置窗口大小
        ffplay -vcodec h264 -x 600 -y 338 -autoexit "$video_file" > /dev/null 2>&1
    done
) &

# ========== 启动失败重试逻辑 ==========
retry_count=0
while [ $retry_count -lt $retry_max ]; do
    if pgrep "$pname" > /dev/null; then
        echo "${pname}启动成功,${ptime}秒后退出"
        break
    fi
    retry_count=$((retry_count + 1))
    echo "启动失败，第 ${retry_count} 次重试..."
    sleep $retry_sleep
done

# 重试耗尽仍未启动，退出
if [ $retry_count -ge $retry_max ]; then
    echo "${pname}启动失败，已达最大重试次数"
    pkill "$pname" 2>/dev/null
    rm -f "$flag_file"
    exit 1
fi
# ======================================

# 正常运行指定时长
sleep "$ptime"

# 停止任务
rm -f "$flag_file"
pkill "$pname" 2>/dev/null
echo "${pname}老化完成"

# 生成完成标记
mkdir -p pass
touch "pass/$(basename "$0").pass"

exit 0
