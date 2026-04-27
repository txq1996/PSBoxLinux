#!/bin/bash
res=$(bin/HuaweiECtool/HuaweiECtool /ecver /ver | awk -F ':' '{print $2}')
bom=1.211

echo "本机:$res"

if [[ $res != $bom ]] 
then
	echo "BOM :$bom"
	echo "需要升级MCU固件"
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0