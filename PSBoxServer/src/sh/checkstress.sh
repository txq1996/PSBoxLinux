#!/bin/bash

PID_FILES=("/run/stress.pid" "/run/memtester.pid" "/run/glxgears.pid" "/run/npu.pid")

# 检查进程是否在运行
check_pid() {
    local pid_file="$1"
    
    # 检查PID文件是否存在
    if [[ ! -f "$pid_file" ]]; then
        echo "错误: PID文件不存在: $pid_file"
        return 1
    fi
    
    # 读取PID
    local pid
    pid=$(cat "$pid_file" 2>/dev/null)
    
    # 检查PID是否为数字
    if [[ ! "$pid" =~ ^[0-9]+$ ]]; then
        echo "错误: PID文件格式不正确: $pid_file"
        return 1
    fi
    
    # 检查进程是否存在
    if ! kill -0 "$pid" 2>/dev/null; then
        echo "错误: 进程不存在 (PID: $pid, 文件: $pid_file)"
        return 1
    fi
    
    echo "进程正在运行: PID=$pid (文件: $pid_file)"
    return 0
}

# 检查所有PID文件
all_running=true
for pid_file in "${PID_FILES[@]}"; do
    if ! check_pid "$pid_file"; then
        all_running=false
    fi
done

# 如果有进程不存在，则退出
if [[ "$all_running" == "false" ]]; then
    echo "有进程异常退出，老化失败，脚本退出，请检查运行日志"
    bash sh/stopstress.sh
    exit 1
fi

echo "所有进程都在正常运行"
exit 0