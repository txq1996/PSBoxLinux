#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  echo "请以ROOT账户运行此脚本"
  exit 1
fi

desktop="/usr/share/applications/LinuxTestTools.desktop"
path="/opt/LinuxTestTools"
startup="/etc/xdg/autostart/LinuxTestTools.desktop"
passwd='Test1234'

echo "==== 开始安装 ===="

rm -rf $path
unzip -q -O utf8 -o data.zip -d $path 

pkill -9 -f "python3 main.py"

# ===============================
# 获取系统信息
# ===============================
declare -u OS=$(cat /etc/issue | xargs)
declare -u ARCH=$(uname -m | xargs)

if [[ $OS =~ 'UNIONTECH' ]] || [[ $OS =~ 'UOS' ]]; then
    OS='UOS'
elif [[ $OS =~ 'KYLIN' ]]; then
    OS='KOS'
else
    OS=$(cat /etc/issue | awk '{print $1}' | xargs | tr 'a-z' 'A-Z')
fi

echo "系统: $OS"
echo "架构: $ARCH"

# ===============================
# 网络检测函数
# ===============================
check_network() {
    echo "检测网络连接..."

    for i in {1..10}; do
        ping -c 1 -W 1 baidu.com >/dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo "网络正常"
            return 0
        fi
        echo "网络未就绪，重试($i/10)..."
        sleep 2
    done

    echo "❌ 网络不可用"
    return 1
}

# ===============================
# 安装依赖（优先离线）
# ===============================
if [ -d "$path/deb/$OS-$ARCH/" ]; then
    echo "使用离线deb安装..."

    apt install -y $path/deb/$OS-$ARCH/*.deb --no-upgrade

    if [ $? -ne 0 ]; then
        echo "⚠️ deb 安装出现错误（可能依赖缺失）"
        read -p "是否继续安装？(Y/N): " choice

        if [[ "$choice" == "Y" || "$choice" == "y" ]]; then
            apt -f install -y
        else
            exit 1
        fi
    fi

else
    echo "未找到离线包，准备在线安装..."

    # ===============================
    # 网络检测
    # ===============================
    check_network
    if [ $? -ne 0 ]; then
        read -p "是否忽略网络错误继续？(Y/N): " choice
        if [[ "$choice" != "Y" && "$choice" != "y" ]]; then
            exit 1
        fi
    fi

    # ===============================
    # 在线安装
    # ===============================
    echo "执行 apt 更新..."
    apt update
    if [ $? -ne 0 ]; then
        echo "⚠️ apt update 失败"
    fi

    echo "安装依赖..."
    apt install -y ntpdate memtester mesa-utils ipmitool alsa-utils lm-sensors ffmpeg xorriso fio lshw zenity curl mplayer jq smartmontools stress python3-psutil python3-requests python3-tk python3-pyaudio python3-pil python3-pil.imagetk scrot

    if [ $? -ne 0 ]; then
        echo "⚠️ 在线安装失败"

        read -p "是否尝试修复依赖并继续？(Y/N): " choice
        if [[ "$choice" == "Y" || "$choice" == "y" ]]; then
            apt -f install -y
        else
            exit 1
        fi
    else
        echo "✅ 在线安装成功"
    fi
fi


# ===============================
# 启动脚本
# ===============================
cat > $path/run.sh << EOF
#!/bin/sh
echo $passwd | sudo -S pkill -9 -f "python3 main.py"
cd $path
xhost +

if [ -f "$OS.sh" ]; then
    bash "$OS.sh"
    echo $passwd | sudo -S rm -rf "$OS.sh"
fi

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


# ===============================
# 桌面图标
# ===============================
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

echo "==== 安装完成 ===="