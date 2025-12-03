#!/bin/bash

(zenity --question --text="是否要清除测试状态？" --width=400 --height=200 --ok-label="是" --cancel-label="否" ) 2>/dev/null
# 检查用户选择的按钮
if [ $? -ne 0 ]; then
  exit 1
fi

rm -rf TestState.json
(pkill -9 -f "python3 main.py";python3 main.py) &