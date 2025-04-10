#!/bin/bash

bin/HuaweiECtool/HuaweiECtool /buzzer /enter
bin/HuaweiECtool/HuaweiECtool /buzzer /set:vocalize

(zenity --question --text="蜂鸣器已打开，请检查，正确则点击正常并继续，错误则点击异常" --width=400 --height=200 --ok-label="正常" --cancel-label="异常" ) 2>/dev/null 
# 检查用户选择的按钮
if [ $? -eq 0 ]; then
  echo "蜂鸣器打开  状态正常"
else
  echo "蜂鸣器打开 状态异常"
  exit 1
fi

bin/HuaweiECtool/HuaweiECtool /buzzer /enter
bin/HuaweiECtool/HuaweiECtool /buzzer /set:not_vocalize
touch pass/$(basename "$0").pass
exit 0
