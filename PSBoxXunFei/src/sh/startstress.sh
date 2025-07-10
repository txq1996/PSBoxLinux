#!/bin/bash
killall -q stress > /dev/null 2>&1
killall -q glxgears > /dev/null 2>&1
killall -q fio > /dev/null 2>&1

#stress 
#TEST CPU thread
CPU=$(cat /proc/cpuinfo|grep 'processor'|wc -l|xargs echo -n)
#TEST RAM (SUM-5)GB
RAM=$(cat /proc/meminfo | grep MemTotal | awk '{print int(($2/1024/1024)-5)}')
#TEST CPU RAM
stress -c $CPU --vm $RAM --vm-bytes 1G > TestLog/stress.log &

#glxgears
#TEST GPU 
glxgears > TestLog/glxgears.log &

#fio
#TEST DISK
fio -directory=./ -ioengine=libaio -direct=1 -thread=1 -iodepth=2 -group_reporting -rw=randwrite -allow_mounted_write=1 -bs=4k -size=1G -runtime=60 -name=fioTest -unlink=1 > TestLog/fiotest.log &

exit 0

#TODO 所有硬盘老化 并检查测试结果

#获取所有分区的挂载点 按容量大小倒序排列
mountpar=$(lsblk -Jlbno NAME,TYPE,MOUNTPOINT,SIZE,PATH | jq -r '.blockdevices|map(select(.type=="part" and .mountpoint!=null))|sort_by(.size)|reverse' |  jq -r '.[]|"\(.path)=\(.mountpoint)"')


#遍历 所有大于100GB的硬盘的PATH
for disk in $(lsblk -Jbdo SIZE,PATH,MODEL,NAME,TYPE | jq -r '.blockdevices|map(select(.type=="disk" and .size > 100*1024*1024*1024))' | jq -r '.[]|"\(.path)"')
do
    #获取最大的挂载点
    mountpath=$(echo "$mountpar" | grep $disk -m 1)
    if [[ $? -ne 0 ]]; then
        echo "错误:硬盘[$disk]未找到挂载点"
        exit -1  
    fi
    #获取挂载点路径
    mountpath=$(echo $mountpath | awk -F '=' '{print $2}')
    echo "硬盘[$disk] 挂载点[$mountpath]"
    #TODO 开始老化
    for i in {1..5}; do
        echo "硬盘[$disk] 挂载点[$mountpath] 开始第$i次循环"
        fio -directory="$mountpath/" -ioengine=libaio -direct=1 -thread=1 -iodepth=2 -group_reporting -rw=randwrite -allow_mounted_write=1 -bs=4k -size=1G -runtime=60 -name=fioTest -unlink=1
        if [[ $? -ne 0 ]]; then
            echo "测试失败:第$i次循环老化失败"
            exit -1  
        fi
    done
done