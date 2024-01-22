#!/bin/sh
os=`cat /etc/issue`
echo "操作系统：$os"
if [[ $os =~ 'UnionTech' ]] || [[ $os =~ 'UOS' ]]
then
	info=`uos-activator-cmd`
	echo "$info"
	if [[ $info =~ '未激活' ]]
	then
		exit 1
	else
		exit 0
	fi
elif [[ $os =~ 'Kylin' ]]
then
	info=`kylin_activation_check`
	echo "$info"
	if [[ $info =~ '未被激活' ]]
	then
		exit 1
	else
		exit 0
	fi
elif [[ $os =~ 'CentOS' ]]
then
	echo "CentOS无需激活"
	exit 0
elif [[ $os =~ 'Ubuntu' ]]
then
	echo "Ubuntu无需激活"
	exit 0
elif [[ $os =~ 'Debian' ]]
then
	echo "Debian无需激活"
	exit 0
else
	echo "不支持的操作系统"
	exit 1
fi
