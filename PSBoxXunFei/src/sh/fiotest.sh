#!/bin/bash

# 获取所有分区挂载点 大于2GB 按容量倒序排列
mountpar=$(lsblk -Jlbno NAME,TYPE,MOUNTPOINT,SIZE,PATH | jq -r '.blockdevices | map(select((.type=="part" or .type=="disk") and .mountpoint!=null and .size > 2*1024*1024*1024)) | sort_by(.size) | reverse | .[] | "\(.path)=\(.mountpoint)"')

# 获取所有大于100GB的硬盘路径
disks=$(lsblk -Jbdo SIZE,PATH,MODEL,NAME,TYPE | jq -r '.blockdevices | map(select(.type=="disk" and .size > 100*1024*1024*1024)) | .[] | .path')

# 验证是否找到硬盘
if [[ -z "$disks" ]]; then
    echo "错误: 未找到大于100GB的硬盘"
    exit 1
fi

# 创建硬盘->最大挂载点的映射
declare -A disk_map
valid_disks=()

for disk in $disks; do
    # 获取该硬盘最大的分区挂载点（使用精确路径匹配）
    mountpoint=$(echo "$mountpar" | awk -v disk="$disk" 'BEGIN{FS="="} $1 ~ "^"disk"[0-9a-z]*$" {print $2; exit}')
    
    if [[ -z "$mountpoint" ]]; then
        echo "错误: 硬盘[$disk]未找到挂载点"
        exit 1
    fi
    
    # 存储到映射表和有效硬盘列表
    disk_map["$disk"]="$mountpoint"
    valid_disks+=("$disk")
    echo "找到: 硬盘[$disk] 挂载点[$mountpoint]"
done

# 对所有有效硬盘进行老化测试
for disk in "${valid_disks[@]}"; do
    mountpath=${disk_map["$disk"]}
    
    
    for ((i=1; i<=15; i++)); do
        echo "硬盘[$disk] 挂载点[$mountpath] 正在进行: 第${i}次循环老化"
        echo "硬盘[$disk] 挂载点[$mountpath] 正在进行: 第${i}次循环老化" >> TestLog/FioTest.log

        # 执行老化测试
        fio --directory="$mountpath/" \
            --ioengine=libaio \
            --direct=1 \
            --thread=1 \
            --iodepth=2 \
            --group_reporting \
            --rw=randwrite \
            --allow_mounted_write=1 \
            --bs=4k \
            --size=1G \
            --runtime=60 \
            --name=fioTest \
            --unlink=1 >> TestLog/FioTest.log
        if (( $? != 0 )); then
            echo "测试失败: 硬盘[$disk] 第${i}次循环老化失败"
            echo "测试失败: 硬盘[$disk] 第${i}次循环老化失败" >> TestLog/FioTest.log
            exit 1
        fi
    done
    echo "完成老化: 硬盘[$disk]"
    echo "完成老化: 硬盘[$disk]" >> TestLog/FioTest.log
done

exit 0
