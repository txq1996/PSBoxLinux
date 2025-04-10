#!/bin/sh
rm -rf TestLog/AudioTest.png
rm -rf TestLog/AudioTest.wav
echo "Start Play Audio"
aplay sample.wav  > /tmp/AudioTestPlay.log 2>&1 &
echo "Start Record Audio"
arecord -d 3 -f cd TestLog/AudioTest.wav  > /tmp/AudioTestRecordTest.log 2>&1

if [ ! -f "TestLog/AudioTest.wav" ]; then
    cat /tmp/AudioTestPlay.log
    cat /tmp/AudioTestRecordTest.log
    exit 1
fi

ffmpeg -i TestLog/AudioTest.wav -filter_complex "showwavespic=s=640x120" -frames:v 1 TestLog/AudioTest.png  > /dev/null 2>&1

if [ ! -f "TestLog/AudioTest.png" ]; then
    exit 1
fi
python3 AudioTest.py