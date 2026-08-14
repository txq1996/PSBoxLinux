#!/bin/bash

# ================= 配置区域 =================
BASE_MOUNT_POINT="/mnt/data"   # 基础挂载点
DEFAULT_FS="ext4"              # 默认文件系统类型 (针对全新未格式化磁盘)
# ===========================================

echo "========================================="
echo "   坤龙&HuaKun工作站 HDD 批量自动挂载    "
echo "========================================="

# 1. 获取所有纯数据盘（排除系统盘、USB设备）
DATA_DISKS=()
for disk in $(lsblk -n -d -o NAME,TYPE,TRAN | awk '$2=="disk" && $3!="usb" {print $1}'); do
    # 检查该磁盘下是否有任何分区被挂载为系统根目录 /
    if ! lsblk -n -o MOUNTPOINT "/dev/$disk" | grep -qw '/'; then
        DATA_DISKS+=("/dev/$disk")
    fi
done

# 2. 校验是否找到了数据盘
if [ ${#DATA_DISKS[@]} -eq 0 ]; then
    echo "[警告] 未检测到需要处理的数据盘。"
    exit 0
fi

echo "[信息] 自动捕获到 ${#DATA_DISKS[@]} 块数据盘: ${DATA_DISKS[*]}"
echo "-----------------------------------------"

# 3. 遍历处理每一块数据盘
MOUNT_INDEX=1
for TARGET_DISK in "${DATA_DISKS[@]}"; do
    echo "[处理中] 正在检查磁盘: $TARGET_DISK"
    PARTITION=""

    # 使用 -P 参数精准提取第一个分区名（彻底避免 └─ 字符干扰）
    FIRST_PART=$(lsblk -n -P -o NAME,PARTTYPE "$TARGET_DISK" | awk -F'"' '$4=="part" {print $2; exit}')
    
    if [ -z "$FIRST_PART" ]; then
        # 情况1：没有分区（或者被 wipefs 清空过），需要新建
        PARTITION="${TARGET_DISK}1"
        echo "  -> 状态: 未分区/无文件系统。开始执行 GPT 分区与格式化..."
        
        parted -s "$TARGET_DISK" mklabel gpt
        parted -s "$TARGET_DISK" mkpart primary 0% 100%
        partprobe "$TARGET_DISK"
        sleep 2
        
        echo "  -> 正在格式化 $PARTITION 为 $DEFAULT_FS..."
        mkfs.$DEFAULT_FS -F "$PARTITION"
        if [ $? -ne 0 ]; then
            echo "  [错误] 格式化失败，跳过该磁盘！"
            continue
        fi
    else
        # 情况2：已有分区，拼接完整路径
        PARTITION="/dev/$FIRST_PART"
        echo "  -> 状态: 已存在分区 $PARTITION，跳过分区与格式化。"
        
        # 检查是否已格式化，获取当前文件系统类型
        CURRENT_FS=$(blkid -s TYPE -o value "$PARTITION")
        if [ -z "$CURRENT_FS" ]; then
            echo "  -> 警告: 分区存在但未检测到文件系统。正在强制格式化为 $DEFAULT_FS..."
            mkfs.$DEFAULT_FS -F "$PARTITION"
        fi
    fi

    # 检查该分区是否已经挂载
    CURRENT_MOUNT=$(lsblk -n -o MOUNTPOINT "$PARTITION")
    if [ -n "$CURRENT_MOUNT" ]; then
        echo "  -> 状态: 已挂载在 $CURRENT_MOUNT，无需操作。"
        echo "-----------------------------------------"
        continue
    fi

    # 智能分配挂载点
    if [ $MOUNT_INDEX -eq 1 ]; then
        CURRENT_MOUNT_POINT="$BASE_MOUNT_POINT"
    else
        CURRENT_MOUNT_POINT="${BASE_MOUNT_POINT}_${MOUNT_INDEX}"
    fi

    echo "  -> 正在挂载 $PARTITION 到 $CURRENT_MOUNT_POINT ..."
    mkdir -p "$CURRENT_MOUNT_POINT"
    mount "$PARTITION" "$CURRENT_MOUNT_POINT"

    if [ $? -ne 0 ]; then
        echo "  [错误] 挂载失败，请检查文件系统！"
        echo "-----------------------------------------"
        continue
    fi

    # ================= 核心：防重复写入与自动清理逻辑 =================
    UUID=$(blkid -s UUID -o value "$PARTITION")
    REAL_FS=$(blkid -s TYPE -o value "$PARTITION")
    FSTAB_ENTRY="UUID=$UUID $CURRENT_MOUNT_POINT $REAL_FS defaults 0 2"

    # 1. 检查 UUID 是否已经完美存在于 fstab 中
    if grep -v '^#' /etc/fstab | grep -q "$UUID"; then
        echo "  -> /etc/fstab 中已包含该 UUID，无需任何修改。"
    else
        # 2. UUID 不在，检查挂载点是否被占用（比如之前 wipefs 导致 UUID 变了）
        if grep -v '^#' /etc/fstab | awk '{print $2}' | grep -qw "$CURRENT_MOUNT_POINT"; then
            echo "  -> 发现挂载点 $CURRENT_MOUNT_POINT 存在旧记录，正在自动替换为新 UUID..."
            # 备份 fstab
            cp /etc/fstab "/etc/fstab.bak.$(date +%Y%m%d%H%M%S)"
            # 删除旧挂载点记录，并追加新记录
            sed -i "\|$CURRENT_MOUNT_POINT|d" /etc/fstab
            echo "# Auto-mounted by KunLong Script on $(date)" >> /etc/fstab
            echo "$FSTAB_ENTRY" >> /etc/fstab
        else
            # 3. UUID 和挂载点都不在，安全追加
            echo "  -> 正在写入 /etc/fstab (UUID=$UUID)..."
            cp /etc/fstab "/etc/fstab.bak.$(date +%Y%m%d%H%M%S)"
            echo "# Auto-mounted by KunLong Script on $(date)" >> /etc/fstab
            echo "$FSTAB_ENTRY" >> /etc/fstab
        fi
    fi

    # ================= 自动修正写入权限与 SELinux 上下文 =================
    # 优先获取执行 sudo 前的真实普通用户名，避免误将权限赋予 root
    if [ -n "$SUDO_USER" ]; then
        REAL_USER="$SUDO_USER"
    else
        REAL_USER=$(whoami)
    fi
    
    echo "  -> 正在修正目录权限与 SELinux 上下文 (Owner: $REAL_USER)..."
    chown -R $REAL_USER:$REAL_USER "$CURRENT_MOUNT_POINT"
    
    # 如果系统开启了 SELinux，自动恢复安全上下文（解决 openEuler 写入拦截问题）
    if command -v getenforce &> /dev/null && [ "$(getenforce)" != "Disabled" ]; then
        restorecon -R "$CURRENT_MOUNT_POINT" > /dev/null 2>&1
    fi

    echo "  [成功] 磁盘 $TARGET_DISK 处理完毕！"
    echo "-----------------------------------------"
    ((MOUNT_INDEX++))
done

echo "[全部完成] 所有数据盘自动化处理结束！当前挂载状态如下："
df -h | grep "$BASE_MOUNT_POINT"