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

    #apt install -y $path/deb/$OS-$ARCH/*.deb --no-upgrade
    dpkg -i $path/deb/$OS-$ARCH/*.deb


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


    if command -v apt &> /dev/null; then
        echo "检测到 apt，执行更新并安装..."
        apt update
        # 直接运行 apt 安装命令
        apt install -y ntpdate memtester mesa-utils ipmitool alsa-utils lm-sensors ffmpeg xorriso fio lshw zenity curl mplayer jq smartmontools stress python3-psutil python3-requests python3-tk python3-pyaudio python3-pil python3-pil.imagetk scrot

    elif command -v dnf &> /dev/null; then
        echo "检测到 dnf ,执行更新并安装..."
        dnf makecache
        dnf install -y ntpdate memtester glx-utils ipmitool alsa-utils lm_sensors ffmpeg xorriso fio lshw zenity curl mplayer jq smartmontools stress python3-psutil python3-requests python3-tkinter python3-pyaudio python3-pillow python3-pillow-tk scrot
    else
        echo "❌ 错误: 系统既没有 apt 也没有 dnf"
        exit 1
    fi

    if [ $? -ne 0 ]; then
        echo "⚠️ 在线安装失败"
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

if [ -f "sh/$OS.sh" ]; then
    bash "sh/$OS.sh"
    echo $passwd | sudo -S rm -rf "sh/$OS.sh"
fi

while true
do
    clear
    if [ ! -f "main.py" ]; then
        break
    fi
    echo $passwd | sudo -S python3 main.py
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