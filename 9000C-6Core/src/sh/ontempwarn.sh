#!/bin/bash
#CPU高温时调用
echo "CPU温度过高 [$1]"

#打开蜂鸣器

#bin/HuaweiECtool/HuaweiECtool /buzzer /enter
#bin/HuaweiECtool/HuaweiECtool /buzzer /set:vocalize

#(zenity --error --text="$1\n测试任务执行失败"  --width=400 --height=200 &)  2>/dev/null 