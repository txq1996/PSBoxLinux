#!/bin/bash
if [ "$EUID" -eq 0 ]; then
  echo "请以普通账户运行此脚本，当前账户：root"
  exit 1
fi
echo -n "请输入ROOT密码："
read passwd
#passwd='1234'
psboxlinxdesktop="`xdg-user-dir DESKTOP`/psboxlinux.desktop"
psboxlinuxpath="/home/${USER}/psboxlinux"
psboxlinuxstartup="/etc/xdg/autostart/psboxlinux.desktop"
yum="yum"
$yum || yum="apt"


echo $passwd | sudo -S $yum update
#echo $passwd | sudo -S $yum upgrade -y
echo $passwd | sudo -S $yum install curl mplayer scrot jq smartmontools python3-psutil python3-tk python3-requests python3-pyaudio python3-pil python3-pil.imagetk lm-sensors stress -y
echo $passwd | sudo -S rm -rf $psboxlinuxpath
unzip -o PSBoxLinux.zip  -d $psboxlinuxpath

cat > $psboxlinuxpath/psboxlinux.sh << EOF
#!/bin/sh
cd $psboxlinuxpath
python3 main.py
EOF

cat > "$psboxlinxdesktop" << EOF
[Desktop Entry]
Exec=$psboxlinuxpath/psboxlinux.sh
Icon=$psboxlinuxpath/psbox.png
Name=PSBox
Type=Application
EOF


cat > $psboxlinuxpath/sh/clearandshutdown.sh << EOF
#!/bin/sh
echo $passwd | sudo -S rm -rf ~/.local/share/Trash/*
echo $passwd | sudo -S rm -rf $psboxlinuxstartup && sync
echo $passwd | sudo -S rm -rf "$psboxlinxdesktop" && sync
echo $passwd | sudo -S rm -rf $psboxlinuxpath && sync
echo $passwd | sudo -S killall python3;poweroff
EOF

cat > $psboxlinuxpath/sh/clear.sh << EOF
#!/bin/sh
echo $passwd | sudo -S rm -rf ~/.local/share/Trash/*
echo $passwd | sudo -S rm -rf $psboxlinuxstartup && sync
echo $passwd | sudo -S rm -rf "$psboxlinxdesktop" && sync
echo $passwd | sudo -S rm -rf $psboxlinuxpath && sync
echo $passwd | sudo -S killall python3
EOF

echo $passwd > "$psboxlinuxpath/passwd"

chmod 755 -R "$psboxlinuxpath/"
chmod +x "$psboxlinxdesktop"
chmod +x "$psboxlinuxpath"/sh/*.sh
echo "$psboxlinxdesktop"
echo $passwd | sudo -S cp "$psboxlinxdesktop" $psboxlinuxstartup && echo "启动项创建成功!"
sync
