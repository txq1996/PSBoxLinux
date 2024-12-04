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
cd $path
while true
do
    clear
    sudo python3 main.py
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

