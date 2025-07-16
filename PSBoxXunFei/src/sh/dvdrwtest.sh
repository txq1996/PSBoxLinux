#!/bin/bash
Pass=-1
DEVICE="/dev/sr0"
TMPTestFile="/tmp/tmptestfile.testfile"
TestFileName="$(date +%Y%m%d%H%M%S).testfile"


dd if=/dev/urandom of=$TMPTestFile bs=10M count=1 > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "测试文件生成失败"
    exit 1
fi
md5=$(md5sum $TMPTestFile | awk '{print $1}')
echo "测试文件生成完成:md5:$md5;开始写入$DEVICE"
umount $DEVICE > /dev/null 2>&1
xorriso -dev $DEVICE -map $TMPTestFile /$TestFileName -commit
if [ $? -ne 0 ]; then
    echo "写入失败"
    exit 1
fi

echo "写入成功,开始读取测试"
umount $DEVICE
echo "开始弹出光驱" 
eject $DEVICE
echo "等待光驱重新插入"
mount_point="/mnt/sr0"
rm -rf $mount_point
mkdir -p $mount_point
while true; do
    sleep 5
    mount $DEVICE $mount_point > /dev/null 2>&1
    if [[ $? -eq 0 ]]; then
        echo "光驱挂载成功"
        break
    fi
done

filepath="$mount_point/$TestFileName"
echo "文件路径:$filepath"
if [[ $(md5sum "$filepath" | awk '{print $1}') == $md5 ]]; then
	echo "MD5校验成功"
	Pass=0
else 
	echo "MD5校验失败"
fi

umount $mount_point && rm -rf $mount_point
exit $Pass