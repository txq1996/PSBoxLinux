#!/bin/bash
CheckDVDNum=1
Pass=-1
FindNum=0
CheckFileName='览峰泰山L-DTP40A 用户手册.pdf'


mount_point=$(lsblk -no MOUNTPOINT /dev/sr0)
if [ -n "$mount_point" ]; then
    echo "挂载路径为: $mount_point"
    FindNum=$(find "$mount_point" -maxdepth 1 -name "$CheckFileName" | wc -l)
else
    mount_point="/mnt/sr0"
    echo "/dev/sr0 未挂载，准备挂载到 $mount_point"
    mkdir -p $mount_point
    mount /dev/sr0 $mount_point
    FindNum=$(find "$mount_point" -maxdepth 1 -name "$CheckFileName" | wc -l)
    umount /mnt/sr0
    rm -rf $mount_point
fi



if ((FindNum >= CheckDVDNum)); then
	echo DVD检测通过；找到DVD数量:$FindNum / $CheckDVDNum
	Pass=0
else 
	echo DVD检测失败；找到DVD数量:$FindNum / $CheckDVDNum
fi

exit $Pass