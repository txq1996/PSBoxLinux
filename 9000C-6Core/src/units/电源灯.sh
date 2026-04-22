#!/bin/bash
#支持 PanguX & PanguY

[ -f /sys/class/leds/blue/brightness ] && chmod 777 /sys/class/leds/blue/brightness 2>/dev/null
[ -f /sys/class/leds/blue/delay_off ] && chmod 777 /sys/class/leds/blue/delay_off 2>/dev/null
[ -f /sys/class/leds/power_led/brightness ] && chmod 777 /sys/class/leds/power_led/brightness 2>/dev/null
[ -f /sys/class/leds/power_led/delay_off ] && chmod 777 /sys/class/leds/power_led/delay_off 2>/dev/null


sleep 1
[ -f /sys/class/leds/blue/brightness ] && echo 0 > /sys/class/leds/blue/brightness 2>/dev/null
[ -f /sys/class/leds/power_led/brightness ] && echo 0 > /sys/class/leds/power_led/brightness 2>/dev/null

if (zenity --question --text="电源灯已设置为[熄灭]，请检查，正确则点击正常并继续，错误则点击异常" --width=400 --height=200 --ok-label="正常" --cancel-label="异常") 2>/dev/null; then
    echo "电源灯 [熄灭] 状态正常"
else
    echo "电源灯 [熄灭] 状态异常"
    exit 1
fi


[ -f /sys/class/leds/blue/brightness ] && echo 255 > /sys/class/leds/blue/brightness 2>/dev/null
[ -f /sys/class/leds/power_led/brightness ] && echo 255 > /sys/class/leds/power_led/brightness 2>/dev/null

if (zenity --question --text="电源灯已设置为[常亮]，请检查，正确则点击正常并继续，错误则点击异常" --width=400 --height=200 --ok-label="正常" --cancel-label="异常") 2>/dev/null; then
    echo "电源灯 [常亮] 状态正常"
else
    echo "电源灯 [常亮] 状态异常"
    exit 1
fi

sleep 1

[ -f /sys/class/leds/blue/trigger ] && echo timer > /sys/class/leds/blue/trigger 2>/dev/null
[ -f /sys/class/leds/blue/delay_off ] && echo 500 > /sys/class/leds/blue/delay_off 2>/dev/null
[ -f /sys/class/leds/power_led/trigger ] && echo timer > /sys/class/leds/power_led/trigger 2>/dev/null
[ -f /sys/class/leds/power_led/delay_off ] && echo 500 > /sys/class/leds/power_led/delay_off 2>/dev/null

if (zenity --question --text="电源灯已设置为[闪烁]，请检查，正确则点击正常并继续，错误则点击异常" --width=400 --height=200 --ok-label="正常" --cancel-label="异常") 2>/dev/null; then
    echo "电源灯 [闪烁] 状态正常"
else
    echo "电源灯 [闪烁] 状态异常"
    exit 1
fi

sleep 1
[ -f /sys/class/leds/blue/brightness ] && echo 255 > /sys/class/leds/blue/brightness 2>/dev/null
[ -f /sys/class/leds/power_led/brightness ] && echo 255 > /sys/class/leds/power_led/brightness 2>/dev/null
echo "测试完成设置电源键灯为常亮状态"


touch "pass/$(basename "$0").pass"
exit 0