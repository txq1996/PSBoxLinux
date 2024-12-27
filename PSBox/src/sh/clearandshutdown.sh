#!/bin/sh
rm -rf /usr/share/applications/LinuxTestTools.desktop
rm -rf /etc/xdg/autostart/LinuxTestTools.desktop
rm /home/*/Pictures/Screenshots/* -rf
rm -rf ~/.local/share/Trash/*
rm -rf /opt/LinuxTestTools
killall python3;poweroff