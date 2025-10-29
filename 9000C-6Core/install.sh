#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "请以ROOT账户运行此脚本"
  exit 1
fi
desktop="/usr/share/applications/LinuxTestTools.desktop"
path="/opt/LinuxTestTools"
startup="/etc/xdg/autostart/LinuxTestTools.desktop"

rm -rf $path
unzip -O utf8 -o data.zip -d $path 


dpkg -i $path/deb/*
cat > $path/run.sh << EOF
#!/bin/sh
gsettings set org.ukui.screensaver sleep-activation-enabled false
gsettings set org.ukui.screensaver close-activation-enabled false
gsettings set org.ukui.screensaver lock-enabled false
gsettings set org.ukui.power-manager sleep-display-ac 0
gsettings set org.ukui.power-manager sleep-display-battery 0
gsettings set org.ukui.power-manager sleep-computer-ac 0
gsettings set org.ukui.power-manager sleep-computer-battery 0
gsettings set org.ukui.power-manager lock-use-screensaver false
gsettings set org.ukui.power-manager lock-use-screensaver false
gsettings set org.ukui.screensaver idle-activation-enabled false
gsettings set org.gnome.desktop.screensaver lock-enabled false
gsettings set org.gnome.desktop.session idle-delay 0
gsettings set org.ukui.screensaver idle-delay -1
gsettings set org.ukui.screensaver idle-lock -1
cd $path
while true
do
    clear
    echo Test1234 | sudo -S python3 main.py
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

cp "$desktop" $startup

chmod 755 -R "$path/"
chmod +x "$desktop"
chmod +x "$startup"

sync

