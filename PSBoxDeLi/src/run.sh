#!/bin/sh
cd /opt/LinuxTestTools
xhost +
while true
do
    clear
    echo Test1234 | sudo -S python3 main.py
    if [ ! -f "main.py" ]; then
        break
    fi
    sleep 1 
done