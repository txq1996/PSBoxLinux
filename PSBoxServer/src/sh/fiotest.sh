#!/bin/bash

mkdir -p TestLog

LOGFILE="TestLog/FioTest.log"


echo "========== FIO TEST START ==========" | tee -a "$LOGFILE"


# 获取所有大于100GB物理磁盘
disks=$(lsblk -Jb -o NAME,TYPE,SIZE,PATH | jq -r '
.blockdevices[]
| select(.type=="disk" and .size > 100*1024*1024*1024)
| .path
')


if [[ -z "$disks" ]]; then
    echo "错误: 未找到大于100GB的硬盘"
    exit 1
fi


declare -A disk_map
valid_disks=()


# 递归获取挂载点
for disk in $disks
do

    mountpoint=$(lsblk -Jb -o NAME,TYPE,SIZE,MOUNTPOINT "$disk" | jq -r '

    def scan:
        . as $node |
        (
            if ($node.mountpoint != null
                and $node.mountpoint != "[SWAP]") then
                {
                    path:$node.mountpoint,
                    size:$node.size
                }
            else
                empty
            end
        ),

        (
            if ($node.children != null) then
                $node.children[] | scan
            else
                empty
            end
        );


    .blockdevices[0]
    | [scan]
    | sort_by(.size)
    | reverse
    | .[0].path // empty

    ')


    if [[ -z "$mountpoint" ]]; then
        echo "错误: 硬盘[$disk]未找到挂载点"
        exit 1
    fi


    disk_map["$disk"]="$mountpoint"
    valid_disks+=("$disk")


    echo "找到: 硬盘[$disk] 最大挂载点[$mountpoint]" | tee -a "$LOGFILE"

done



# 开始fio老化
for disk in "${valid_disks[@]}"
do

    mountpath=${disk_map[$disk]}


    for ((i=1;i<=5;i++))
    do

        echo "硬盘[$disk] 挂载点[$mountpath] 第${i}次循环老化" \
        | tee -a "$LOGFILE"


        fio \
        --directory="$mountpath" \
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
        --unlink=1 \
        >> "$LOGFILE" 2>&1


        if (( $? != 0 ))
        then
            echo "测试失败: 硬盘[$disk] 第${i}次失败" \
            | tee -a "$LOGFILE"

            exit 1
        fi

    done


    echo "完成老化: $disk" | tee -a "$LOGFILE"

done


echo "========== FIO TEST END ==========" | tee -a "$LOGFILE"

exit 0