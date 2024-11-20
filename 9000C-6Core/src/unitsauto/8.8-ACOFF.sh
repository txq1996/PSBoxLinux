#!/bin/bash

res=$(bin/HuaweiECtool/HuaweiECtool /ac /enter)
echo "进入AC模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi


res=$(bin/HuaweiECtool/HuaweiECtool /ac /set:off)
echo "设置AC off[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi



res=$(bin/HuaweiECtool/HuaweiECtool /ac /exit)
echo "退出AC模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi


touch /run/pass/$(basename "$0").pass
exit 0