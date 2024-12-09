#!/bin/bash
res=$(bin/HuaweiECtool/HuaweiECtool /mfg /enter)
echo "进入MFG测试模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi





#关闭工厂模式
res=$(bin/HuaweiECtool/HuaweiECtool /mfg /set:close)
echo "关闭工厂模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi

echo "检查工厂模式是否关闭"
res=$(bin/HuaweiECtool/HuaweiECtool /mfg /getstatus)
echo "工厂模式[$res]"
if [[ $res == 'open' ]] 
then
	echo "关闭工厂模式错误"
	exit 1
fi


res=$(bin/HuaweiECtool/HuaweiECtool /mfg /exit)
echo "退出MFG测试模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi


touch /run/pass/$(basename "$0").pass

exit 0