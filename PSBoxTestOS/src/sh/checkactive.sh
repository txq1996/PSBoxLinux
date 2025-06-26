#!/bin/bash
declare -u os=`cat /etc/issue | xargs`
os1=`cat /etc/issue | xargs`

echo "操作系统：$os1"
if [[ $os =~ 'UNIONTECH' ]] || [[ $os =~ 'UOS' ]]
then
	info=`uos-activator-cmd`
	echo "$info"
	if [[ $info =~ '未激活' ]] || [[ $info =~ '试用期' ]]
	then
		exit 1
	else
		exit 0
	fi
elif [[ $os =~ 'KYLIN' ]]
then
	info=`kylin_activation_check`
	echo "$info"
	if [[ $info =~ '未被激活' ]] || [[ $info =~ '试用期' ]] || [[ $info =~ 'LICENSE检测失败' ]]
	then
		exit 1
	else
		exit 0
	fi
elif [[ $os =~ 'CENTOS' ]]
then
	echo "CentOS无需激活"
	exit 0
elif [[ $os =~ 'UBUNTU' ]]
then
	echo "Ubuntu无需激活"
	exit 0
elif [[ $os =~ 'LOONGNIX' ]]
then
	echo "loongnix无需激活"
	exit 0
elif [[ $os =~ 'DEBIAN' ]]
then
	echo "Debian无需激活"
	exit 0
else
	echo "不支持的操作系统"
	exit 1
fi
