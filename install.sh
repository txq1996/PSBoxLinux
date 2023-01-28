#!/bin/bash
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
echo $passwd | sudo -S $yum install mplayer scrot kdialog jq smartmontools python3-psutil python3-tk python3-requests python3-pyaudio python3-pil python3-pil.imagetk lm-sensors stress -y || echo 组件安装失败
echo $passwd | sudo -S rm -rf $psboxlinuxpath
unzip -o PSBoxLinux.zip  -d $psboxlinuxpath

cat > $psboxlinuxpath/psboxlinux.sh << EOF
#!/bin/sh
echo $passwd | sudo -S pulseaudio --start --log-target=syslog
cd $psboxlinuxpath
echo $passwd | sudo -S python3 main.py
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
echo $passwd | sudo -S rm -rf $psboxlinuxstartup && sync
echo $passwd | sudo -S rm -rf "$psboxlinxdesktop" && sync
echo $passwd | sudo -S rm -rf $psboxlinuxpath && sync
echo $passwd | sudo -S killall python3 && sync
EOF

chmod 755 -R "$psboxlinuxpath/"
chmod +x "$psboxlinxdesktop"
chmod +x "$psboxlinuxpath"/sh/*.sh
echo "$psboxlinxdesktop"
echo $passwd | sudo -S cp "$psboxlinxdesktop" $psboxlinuxstartup && echo "启动项创建成功!"
sync
