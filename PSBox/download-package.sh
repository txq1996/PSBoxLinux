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
apt install ntpdate memtester mesa-utils ipmitool alsa-utils lm-sensors ffmpeg xorriso fio lshw zenity curl mplayer jq smartmontools stress-ng python3-psutil python3-requests python3-tk scrot dmidecode unzip zip net-tools -y --download-only   
tar -C /var/cache/apt/archives -cvf "/$OS-$ARCH.tar"  /var/cache/apt/archives/*.deb
