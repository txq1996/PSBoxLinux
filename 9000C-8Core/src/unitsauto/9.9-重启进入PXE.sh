#!/bin/bash
#0表示是HDD/UFS启动，1是磁盘启动，2是pxe启动，3是USB启动,按需编辑数字顺序

rm -rf flag/AutoRun

#后续操作不可逆
#echo "后续操作不可逆，退出测试"
#exit 1

mount -o rw,remount /boot/efi && echo "挂载boot/efi可读写"

rm -rf /boot/efi/* || exit 1

#直接删除EFI分区 进入PXE安装
# echo "HwBootOrder=2013" > /boot/efi/EFI/BOOT/HwBootOrder.ini && echo "启动项修改成功"

sync
echo "系统即将重启"
sleep 5
init 6
sleep 10