#!/bin/bash
res=$(bin/HuaweiECtool/HuaweiECtool /fan /enter)
echo "进入风扇测试模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi

#低速测试
res=$(bin/HuaweiECtool/HuaweiECtool /fan /set_speed:1,1300)
echo "设置转速为1300 [$res] 校验范围1000-1600"
if [[ $res != 'pass' ]] 
then
	exit 1
fi
#等待风扇
sleep 3
speed=$(bin/HuaweiECtool/HuaweiECtool /fan /get_speed:1)
echo  "转速:$speed"
if [ "$speed" -ge 1000 ] && [ "$speed" -le 1600 ]; then
    echo  "" > /dev/null
else
	exit 1
fi

#中速测试
res=$(bin/HuaweiECtool/HuaweiECtool /fan /set_speed:1,2000)
echo "设置转速为2000 [$res] 校验范围1700-2300"
if [[ $res != 'pass' ]] 
then
	exit 1
fi
#等待风扇
sleep 3
speed=$(bin/HuaweiECtool/HuaweiECtool /fan /get_speed:1)
echo  "转速:$speed"
if [ "$speed" -ge 1700 ] && [ "$speed" -le 2300 ]; then
    echo  "" > /dev/null
else
	exit 1
fi

#高速测试
res=$(bin/HuaweiECtool/HuaweiECtool /fan /set_speed:1,2700)
echo "设置转速为2700 [$res] 校验范围2400-3000"
if [[ $res != 'pass' ]] 
then
	exit 1
fi
#等待风扇
sleep 3
speed=$(bin/HuaweiECtool/HuaweiECtool /fan /get_speed:1)
echo  "转速:$speed"
if [ "$speed" -ge 2400 ] && [ "$speed" -le 3000 ]; then
    echo  "" > /dev/null
else
	exit 1
fi


res=$(bin/HuaweiECtool/HuaweiECtool /fan /exit)
echo "退出风扇测试模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi


touch pass/$(basename "$0").pass
exit 0