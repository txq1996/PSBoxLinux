#!/bin/sh
rm -rf TestLog/AudioTest.png
rm -rf TestLog/AudioTest.wav
rm -rf /tmp/AudioTest.wav
rm -rf sample.png
#获取普通账户
user=$(users | awk '{print $1}')
#播放
sudo -u $user bash -c 'aplay sample.wav &'
#录音
sudo -u $user bash -c 'arecord -D hw:0,0 -d 3 -f dat /tmp/AudioTest.wav'
#生成波形图
ffmpeg -hide_banner -loglevel error -i sample.wav -filter_complex "showwavespic=s=640x120" -frames:v 1 sample.png
ffmpeg -hide_banner -loglevel error -i /tmp/AudioTest.wav -filter_complex "showwavespic=s=640x120" -frames:v 1 TestLog/AudioTest.png

if [ -f "TestLog/AudioTest.png" ]; then
	cp /tmp/AudioTest.wav TestLog/AudioTest.wav
else
    exit 1
fi
python3 AudioTest.py