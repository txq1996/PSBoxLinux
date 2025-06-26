#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "请以ROOT账户运行此脚本"
  exit 1
fi
desktop='/usr/share/applications/LinuxTestTools.desktop'
path='/opt/LinuxTestTools'
startup='/etc/xdg/autostart/LinuxTestTools.desktop'
passwd='Test1234'

rm -rf $path
unzip -q -O utf8 -o data.zip -d $path 


declare -u OS=$(cat /etc/issue | xargs)
declare -u ARCH=$(uname -m| xargs)
if [[ $OS =~ 'UNIONTECH' ]] || [[ $OS =~ 'UOS' ]]
then
	OS='UOS'
elif [[ $OS =~ 'KYLIN' ]]
then
	OS='KOS'
else
	declare -u OS=$(cat /etc/issue | awk '{print $1}' | xargs)
fi

if [ -d "$path/deb/$OS-$ARCH/" ]; then
    dpkg -i $path/deb/$OS-$ARCH/*
else
    echo "未找到 $OS-$ARCH 对应的依赖包，请联系技术支持，或使用在线安装"
	exit 1
fi


#启动脚本
cat > "$path/run.sh" << EOF
#!/bin/bash
export DISPLAY=:0
gsettings set org.ukui.power-manager sleep-display-ac 0
gsettings set org.ukui.power-manager sleep-display-battery 0
gsettings set org.ukui.power-manager sleep-computer-ac 0
gsettings set org.ukui.power-manager sleep-computer-battery 0
gsettings set org.ukui.power-manager lock-use-screensaver false
gsettings set org.ukui.power-manager lock-use-screensaver false
gsettings set org.ukui.screensaver lock_enabled false
gsettings set org.ukui.screensaver idle-activation-enabled false
gsettings set org.gnome.desktop.screensaver lock-enabled false
gsettings set org.gnome.desktop.session idle-delay 0
gsettings set org.ukui.screensaver idle-delay -1
gsettings set org.ukui.screensaver idle-lock -1
gsettings set org.ukui.screensaver idle-activation-enabled false
echo $passwd | sudo -S  systemctl restart upower
cd $path
xhost +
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
