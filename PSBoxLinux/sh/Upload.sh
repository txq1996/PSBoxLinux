#!/bin/sh
umount /mnt/ScreenShot
rm -rf /mnt/ScreenShot
mkdir -p /mnt/ScreenShot
mkdir -p Upload
mount -t cifs -o "rw,dir_mode=0777,file_mode=0777,username=guest,password=guest" //192.168.110.3/Share/ScreenShot /mnt/ScreenShot || exit 1
cd Upload
scrot ScreentShot.png || exit 1
cd ..
rm -rf Upload.zip
zip Upload.zip Upload/ -r || exit 1
cp Upload.zip /mnt/ScreenShot/$1.zip || exit 1
umount /mnt/ScreenShot || exit 1
rm -rf /mnt/ScreenShot || exit 1