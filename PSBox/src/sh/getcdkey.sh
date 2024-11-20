#!/bin/bash
declare -u os=`cat /etc/issue | xargs`
echo "" > /tmp/oscdkey
if [[ $os =~ 'UNIONTECH' ]] || [[ $os =~ 'UOS' ]]
then
	info=`uos-activator-cmd`
	if [[ $info =~ '未激活' ]] || [[ $info =~ '试用期' ]]
	then
		exit 1
	else
		uos-activator-cmd | grep '序列号' > /tmp/oscdkey
		exit 0
	fi
elif [[ $os =~ 'KYLIN' ]]
then
	info=`kylin_activation_check`
	if [[ $info =~ '未被激活' ]] || [[ $info =~ '试用期' ]] || [[ $info =~ 'LICENSE检测失败' ]]
	then
		exit 1
	else
		kylin_activation_check > /tmp/oscdkey
		exit 0
	fi
else
	echo "不支持的操作系统"
	exit 1
fi
