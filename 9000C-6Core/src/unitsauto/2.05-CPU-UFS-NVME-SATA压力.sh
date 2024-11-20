#!/bin/bash
ptime=7200

#启动CPU测试
nohup stress-ng --cpu 3 --io 3 --vm-bytes 10000000 --vm-keep --verbose > /dev/null 2>&1 &

#启动UFS测试
(
    touch /run/ufsfiorun
    while true; do
        if [ ! -f "/run/ufsfiorun" ]; then
	        break
        fi
        fio -directory=./ -rw=randrw -rwmixread=50 -ioengine=sync -direct=0 -filesize=1G -unlink=1 -name=job1 -size=10% -bs=512 -name=job2 -size=5% -bs=1k -name=job3 -size=5% -bs=2k -name=job4 -size=60% -bs=4k -name=job5 -size=10% -bs=8k -name=job6 -size=5% -bs=16k -name=job7 -size=5% -bs=32k > /dev/null
        sleep 1
    done
) &


#启动SATA测试
nohup fio -filename=/dev/sde -ioengine=libaio -direct=1 -thread=1 -iodepth=2 -group_reporting -rw=randwrite -allow_mounted_write=1 -bs=4k -size=1G -runtime=60 -name=fioTest > /dev/null 2>&1 &

#启动NVME测试
nohup fio -filename=/dev/nvme0n1 -ioengine=libaio -direct=1 -thread=1 -iodepth=2 -group_reporting -rw=randwrite -allow_mounted_write=1 -bs=4k -size=1G -runtime=60 -name=fioTest > /dev/null 2>&1 &

echo "等待: $ptime秒"

sleep $ptime
rm -rf /run/ufsfiorun
pkill stress-ng
pkill fio

echo "老化完成"

touch pass/$(basename "$0").pass
exit 0