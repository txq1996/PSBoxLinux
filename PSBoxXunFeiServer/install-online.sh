#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "请以ROOT账户运行此脚本"
  exit 1
fi
desktop='/usr/share/applications/LinuxTestTools.desktop'
path='/opt/LinuxTestTools'
startup='/etc/xdg/autostart/LinuxTestTools.desktop'
passwd='aipc@123'

rm -rf $path
unzip -q -O utf8 -o data.zip -d $path 

yum > /dev/null 2>&1 && (yum makecache; yum install ntpdate ipmitool alsa-utils lm_sensors ffmpeg xorriso fio lshw zenity curl mplayer jq smartmontools stress python3-psutil python3-requests python3-pyopengl-tk ImageMagick -y)
apt > /dev/null 2>&1 && (apt update;    apt install ntpdate ipmitool alsa-utils lm-sensors ffmpeg xorriso fio lshw zenity curl mplayer jq smartmontools stress python3-psutil python3-requests python3-tk python3-pyaudio python3-pil python3-pil.imagetk scrot -y)


#启动脚本
cat > $path/run.sh << EOF
#!/bin/sh
cd $path
xhost +
#python3 main.py
echo $passwd | sudo -S python3 main.py
EOF

#桌面快捷方式
cat > "$desktop" << EOF
[Desktop Entry]
Exec=$path/run.sh
Icon=$path/logo.png
Name=Linux测试工具
Type=Application
Terminal=false
EOF



cp "$desktop" $startup
chmod 755 -R "$path/"
chmod +x "$desktop"
chmod +x "$startup"
sync
