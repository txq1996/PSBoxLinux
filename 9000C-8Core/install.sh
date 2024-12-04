#!/bin/bash
if [ "$EUID" -eq 0 ]; then
  echo "请以普通账户运行此脚本，当前账户：root"
  exit 1
fi
echo -n "请输入ROOT密码："
read passwd

desktop="/tmp/LinuxTestTools.desktop"
path="/home/${USER}/LinuxTestTools"
startup="/etc/xdg/autostart/LinuxTestTools.desktop"

echo $passwd | sudo -S rm -rf $path
unzip -O utf8 -o data.zip -d $path 
#echo $passwd | sudo -S sudo apt update
#echo $passwd | sudo -S apt install lshw zenity curl mplayer scrot jq smartmontools stress ntpdate curl python3-psutil python3-tk  -y
echo $passwd | sudo -S dpkg -i $path/deb/*
cat > $path/run.sh << EOF
#!/bin/sh
cd $path
xhost +
while true
do
    clear
    echo $passwd | sudo -S python3 main.py
    if [ ! -f "main.py" ]; then
        break
    fi
    sleep 1 
done

EOF

cat > "$desktop" << EOF
[Desktop Entry]
Exec=$path/run.sh
Icon=$path/logo.png
Name=Linux测试工具
Type=Application
Terminal=true
EOF

echo $passwd | sudo -S cp "$desktop" $startup
echo $passwd | sudo -S cp "$desktop" /usr/share/applications/LinuxTestTools.desktop
chmod 755 -R "$path/"
echo $passwd | sudo -S chmod +x "$desktop"
echo $passwd | sudo -S chmod +x "$startup"

sync

