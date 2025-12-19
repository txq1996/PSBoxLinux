#!/bin/bash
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





rm -rf /var/cache/apt/archives/*.deb
apt update
apt install memtester mesa-utils alsa-utils ffmpeg xorriso fio lshw zenity curl mplayer scrot jq smartmontools lm-sensors stress python3-psutil python3-tk python3-requests python3-pyaudio python3-pil python3-pil.imagetk -y --download-only   
tar -C /var/cache/apt/archives -cvf "/$OS-$ARCH.tar"  /var/cache/apt/archives/*.deb

