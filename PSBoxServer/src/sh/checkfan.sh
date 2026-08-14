#!/bin/bash
Pass=0

ManFanCtrl -a

if systemctl is-active --quiet autofanctrl*; then
    echo "autofanctrl 服务正在运行"
else
    echo "autofanctrl 未在运行"
    Pass=-1
fi


exit $Pass