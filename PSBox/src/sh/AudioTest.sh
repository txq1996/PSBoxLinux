#!/bin/sh
rm -rf TestLog/AudioTest.png
rm -rf TestLog/AudioTest.wav
rm -rf /tmp/AudioTest.wav
rm -rf sample.png
#获取CPU厂商
declare -u CPUMF=$(dmidecode -s processor-manufacturer)
declare	-u CPU=$(dmidecode -s processor-version)
#获取普通账户
user=$(users | awk '{print $1}')
#播放
sudo -u $user bash -c 'aplay sample.wav &'

#录音
sudo -u $user bash -c 'arecord -d 3 -f dat /tmp/AudioTest.wav'

#录音
#可能需要根据不同平台录制不同设备，部分平台没有插入音频线时也能录制到声音，需要指定录制设备，
#华为设备
#if [[ $CPUMF =~ 'HUAWEI' ]] 
#then 
#	sudo -u $user bash -c 'arecord -D hw:0,0 -d 3 -f dat /tmp/AudioTest.wav' 
#elif [[ $CPUMF =~ 'LOONGSON' ]] 
#then 
#	sudo -u $user bash -c 'arecord -D hw:0,0 -d 3 -f dat /tmp/AudioTest.wav' 
#无次问题的其他设备录制默认声卡即可
#else
#	sudo -u $user bash -c 'arecord -d 3 -f dat /tmp/AudioTest.wav'
#fi


#生成波形图
ffmpeg -hide_banner -loglevel error -i sample.wav -filter_complex "showwavespic=s=640x120" -frames:v 1 sample.png
ffmpeg -hide_banner -loglevel error -i /tmp/AudioTest.wav -filter_complex "showwavespic=s=640x120" -frames:v 1 TestLog/AudioTest.png

if [ -f "TestLog/AudioTest.png" ]; then
	cp /tmp/AudioTest.wav TestLog/AudioTest.wav
	#多个音频测试标记
	if [ ! -z "$1" ]; then
		cp TestLog/AudioTest.wav "TestLog/AudioTest$1.wav"
		cp TestLog/AudioTest.png "TestLog/AudioTest$1.png"
	fi
	
else
    exit 1
fi
python3 main.py AudioTest $1
EXIT_STATUS=$?

if [ ! -z "$1" ]; then
	rm -rf TestLog/AudioTest.png
	rm -rf TestLog/AudioTest.wav
fi

exit $EXIT_STATUS