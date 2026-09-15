#!/bin/sh
killall -q stress-ng > /dev/null 2>&1
killall -q glxgears > /dev/null 2>&1
killall -q fio > /dev/null 2>&1
rm -rf /usr/share/applications/LinuxTestTools.desktop
rm -rf /etc/xdg/autostart/LinuxTestTools.desktop
rm /home/*/Pictures/Screenshots/* -rf
rm -rf ~/.local/share/Trash/*
rm -rf /opt/LinuxTestTools
killall python3;poweroff