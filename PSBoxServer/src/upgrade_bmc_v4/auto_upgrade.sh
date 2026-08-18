#!/bin/bash

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========== 开始检查并安装缺失工具 ==========${NC}"

# 1. 检查并安装 sshpass
if ! command -v sshpass &> /dev/null; then
    echo -e "${YELLOW}[!] sshpass 未找到，正在尝试安装...${NC}"
    if command -v apt-get &> /dev/null; then
        sudo apt-get update && sudo apt-get install -y sshpass
    elif command -v yum &> /dev/null; then
        sudo yum install -y epel-release && sudo yum install -y sshpass
    elif command -v apk &> /dev/null; then
        sudo apk add --no-cache sshpass
    else
        echo "[X] 无法识别包管理器，请手动安装 sshpass"
        exit 1
    fi
else
    echo "[✓] sshpass 已安装"
fi

# 2. 检查并安装 ipmitool
if ! command -v ipmitool &> /dev/null; then
    echo -e "${YELLOW}[!] ipmitool 未找到，正在尝试安装...${NC}"
    if command -v apt-get &> /dev/null; then
        sudo apt-get update && sudo apt-get install -y ipmitool
    elif command -v yum &> /dev/null; then
        sudo yum install -y ipmitool
    elif command -v apk &> /dev/null; then
        sudo apk add --no-cache ipmitool
    else
        echo "[X] 无法识别包管理器，请手动安装 ipmitool"
        exit 1
    fi
else
    echo "[✓] ipmitool 已安装"
fi

# 3. 检查并安装 telnet
if ! command -v telnet &> /dev/null; then
    echo -e "${YELLOW}[!] telnet 未找到，正在尝试安装...${NC}"
    if command -v apt-get &> /dev/null; then
        sudo apt-get update && sudo apt-get install -y telnet
    elif command -v yum &> /dev/null; then
        sudo yum install -y telnet
    elif command -v apk &> /dev/null; then
        # Alpine 的 telnet 通常在 busybox-extras 中
        sudo apk add --no-cache busybox-extras
    else
        echo "[X] 无法识别包管理器，请手动安装 telnet"
        exit 1
    fi
else
    echo "[✓] telnet 已安装"
fi

echo -e "${GREEN}========== 工具检查完成 ==========${NC}"

# 检查 upgrade_firmware 是否存在
if [ ! -f "./upgrade_firmware" ]; then
    echo "[X] 错误：当前目录下未找到 ./upgrade_firmware 文件"
    exit 1
fi

echo -e "${GREEN}========== 开始执行固件升级程序 (选项 11) ==========${NC}"

# 使用 echo 传递选项 11 给脚本
# 如果脚本需要交互，也可以改用 expect，但通常简单的数字选择 echo 即可
printf "11\n0\n" | ./upgrade_firmware

echo -e "${GREEN}========== 升级程序执行结束 ==========${NC}"
