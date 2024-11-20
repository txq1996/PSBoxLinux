#!/bin/bash
res=$(dmidecode -s bios-version)
default=default/biosver
info=info/biosver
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
	echo "需要升级BIOS固件"
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0