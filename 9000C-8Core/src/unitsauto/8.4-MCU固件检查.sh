#!/bin/bash
res=$(bin/HuaweiECtool/HuaweiECtool /ecver /ver | awk -F ':' '{print $2}')
default=default/mcuver
info=info/mcuver
bom=???


echo "本机:$res"
echo -n "$res" > $info

if [ -f "$default" ]; then
	bom=$(cat "$default")
else
	echo  "BOM信息读取失败"
	exit 1	
fi



if [[ $res != $bom ]] 
then
	echo "BOM :$bom"
	echo "需要升级MCU固件"
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0