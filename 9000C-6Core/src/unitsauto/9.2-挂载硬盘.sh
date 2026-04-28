#!/bin/bash
set -e

DISK_LIST=(
    "/dev/sdg:/mnt/sdg"
    "/dev/nvme0n1:/mnt/nvme0n1"
)

# 错误处理函数
error_exit() {
    echo "错误: $1" >&2
    exit 1
}


process_disk() {
    local DEV_PATH=$1
    local MOUNT_PATH=$2

    echo "正在处理设备: $DEV_PATH"

    if [ ! -b "$DEV_PATH" ]; then
        echo "跳过: 设备 $DEV_PATH 不存在。"
        return 0
    fi

    echo "正在格式化 $DEV_PATH ..."
    mkfs.ext4 -F "$DEV_PATH" || error_exit "格式化 $DEV_PATH 失败"
    echo "创建挂载点 $MOUNT_PATH ..."
    mkdir -p "$MOUNT_PATH" || error_exit "创建目录 $MOUNT_PATH 失败"

    mount "$MOUNT_PATH" || mount "$DEV_PATH" "$MOUNT_PATH" || error_exit "挂载 $DEV_PATH 失败"

    chmod 777 "$MOUNT_PATH"
    
    echo "成功: $DEV_PATH 已挂载至 $MOUNT_PATH"
}


if [ "$EUID" -ne 0 ]; then
    echo "请以 root 权限运行此脚本。"
    exit 1
fi

for item in "${DISK_LIST[@]}"; do
    DEVICE="${item%%:*}"
    TARGET="${item##*:}"
    process_disk "$DEVICE" "$TARGET"
done

echo "所有操作成功完成"
exit 0