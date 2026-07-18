#!/bin/sh
gsettings set org.ukui.screensaver sleep-activation-enabled false
gsettings set org.ukui.screensaver close-activation-enabled false
gsettings set org.ukui.screensaver lock-enabled false
gsettings set org.ukui.power-manager sleep-display-ac 0
gsettings set org.ukui.power-manager sleep-display-battery 0
gsettings set org.ukui.power-manager sleep-computer-ac 0
gsettings set org.ukui.power-manager sleep-computer-battery 0
gsettings set org.ukui.power-manager lock-use-screensaver false
gsettings set org.ukui.power-manager lock-use-screensaver false
gsettings set org.ukui.screensaver idle-activation-enabled false
gsettings set org.gnome.desktop.screensaver lock-enabled false
gsettings set org.gnome.desktop.session idle-delay 0
gsettings set org.ukui.screensaver idle-delay -1
gsettings set org.ukui.screensaver idle-lock -1
pkill -9 -f ukui-new-function-introduction