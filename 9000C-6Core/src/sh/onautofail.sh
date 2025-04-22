#!/bin/bash
#测试项目运行失败时调用
echo "测试 FAIL [$1]"

#删除测试成功FAIL
rm -rf /run/pass/$1.pass
rm -rf pass/$1.pass

rm -rf flag/AutoRun

pkill zenity
#打开蜂鸣器

bin/HuaweiECtool/HuaweiECtool /buzzer /enter
bin/HuaweiECtool/HuaweiECtool /buzzer /set:vocalize
#bin/HuaweiECtool/HuaweiECtool /buzzer /set:not_vocalize

(zenity --error --text="$1\n测试任务执行失败"  --width=400 --height=200 &)  2>/dev/null 