#!/bin/bash
Pass=0


if systemctl is-active --quiet autofanctrl-aipc-ps.service; then
    echo "autofanctrl-aipc-ps 服务正在运行"
else
    echo "autofanctrl-aipc-ps 未在运行"
    Pass=-1
fi


exit $Pass