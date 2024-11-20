#!/bin/bash

#写入
bin/efuse_key_tool/efuse_key_tool set_secure_debug 1


#读取
res=$(bin/efuse_key_tool/efuse_key_tool read_secure_debug)

#判断
if [[ $res =~ 'secure debug value is 1' ]]
then
	echo "写入securedebug key 成功"
else
	echo "$res"
	echo "写入securedebug key 失败"
	exit 1
fi


touch pass/$(basename "$0").pass
exit 0