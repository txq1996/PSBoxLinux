#!/bin/bash

ptime=5400
log_dir="/tmp/fio_logs"
mkdir -p $log_dir

# 清理环境
rm -f /run/ufsfiorun
pkill stress > /dev/null 2>&1
pkill fio > /dev/null 2>&1

## --- 1. 启动 CPU/VM 测试 ---
echo "启动 CPU/VM 老化测试..."
nohup stress --cpu 3 --io 3 --vm-bytes 10M --vm-keep --verbose > "$log_dir/stress.log" 2>&1 &

## --- 2. 启动 UFS 测试 ---
echo "启动 UFS 测试..."
touch /run/ufsfiorun
(
    while [ -f "/run/ufsfiorun" ]; do
        # 捕获单次运行的错误
        fio_output=$(fio -directory=./ -rw=randrw -rwmixread=50 -ioengine=sync -direct=0 -filesize=1G -unlink=1 \
            -name=job1 -size=10% -bs=512 -name=job2 -size=5% -bs=1k -name=job3 -size=5% -bs=2k \
            -name=job4 -size=60% -bs=4k -name=job5 -size=10% -bs=8k -name=job6 -size=5% -bs=16k \
            -name=job7 -size=5% -bs=32k 2>&1)
        
        if [ $? -ne 0 ]; then
            echo "FAILED" > "$log_dir/ufs_status"
            echo "$fio_output" > "$log_dir/ufs_error.log"
            rm -f /run/ufsfiorun
            exit 1
        fi
        sleep 1
    done
) &
ufs_pid=$!

## --- 3. 启动 SATA 测试 ---
sata_dev="/dev/sdg"
sata_pid=""
if [ -b "$sata_dev" ]; then
    echo "启动 SATA 测试: $sata_dev"
    nohup fio -filename=$sata_dev -ioengine=libaio -direct=1 -thread=1 -iodepth=2 -group_reporting \
          -rw=randwrite -allow_mounted_write=1 -bs=4k -size=1G -runtime=$ptime -name=fioSata \
          > "$log_dir/sata.log" 2>&1 &
    sata_pid=$!
else
    echo "跳过 SATA 测试: 设备 $sata_dev 不存在"
fi

## --- 4. 启动 NVME 测试 ---
nvme_dev="/dev/nvme0n1"
nvme_pid=""
if [ -b "$nvme_dev" ]; then
    echo "启动 NVME 测试: $nvme_dev"
    nohup fio -filename=$nvme_dev -ioengine=libaio -direct=1 -thread=1 -iodepth=2 -group_reporting \
          -rw=randwrite -allow_mounted_write=1 -bs=4k -size=1G -runtime=$ptime -name=fioNvme \
          > "$log_dir/nvme.log" 2>&1 &
    nvme_pid=$!
else
    echo "跳过 NVME 测试: 设备 $nvme_dev 不存在"
fi

echo "老化中，预计持续 ${ptime}s..."

## --- 5. 循环监控与错误处理 ---
elapsed=0
error_found=0

while [ $elapsed -lt $ptime ]; do
    # 检查 UFS
    if [ -f "$log_dir/ufs_status" ]; then
        echo -e "\n[错误] UFS 测试失败！详细日志如下："
        cat "$log_dir/ufs_error.log"
        error_found=1 && break
    fi

    # 检查 SATA (如果进程提前结束)
    if [ -n "$sata_pid" ] && ! kill -0 $sata_pid 2>/dev/null; then
        wait $sata_pid
        if [ $? -ne 0 ]; then
            echo -e "\n[错误] SATA 测试失败！详细日志如下："
            cat "$log_dir/sata.log"
            error_found=1 && break
        fi
    fi

    # 检查 NVME
    if [ -n "$nvme_pid" ] && ! kill -0 $nvme_pid 2>/dev/null; then
        wait $nvme_pid
        if [ $? -ne 0 ]; then
            echo -e "\n[错误] NVME 测试失败！详细日志如下："
            cat "$log_dir/nvme.log"
            error_found=1 && break
        fi
    fi

    sleep 30
    ((elapsed+=30))
    printf "\r进度: [%d/%d] 秒" "$elapsed" "$ptime"
done

## --- 6. 清理与结果 ---
echo -e "\n正在停止所有测试进程..."
rm -f /run/ufsfiorun
pkill -P $$ > /dev/null 2>&1
pkill stress > /dev/null 2>&1
pkill fio > /dev/null 2>&1

if [ $error_found -eq 0 ] && [ $elapsed -ge $ptime ]; then
    echo "老化测试【通过】"
    mkdir -p pass
    touch "pass/$(basename "$0").pass"
    rm -rf "$log_dir"
    exit 0
else
    echo "老化测试【失败】"
    exit 1
fi