#!/bin/bash
res=$(dmidecode -s bios-version)
bom=1.00.13

echo "本机:$res"


if [[ $res != $bom ]] 
then
	echo "BOM :$bom"
	echo "需要升级BIOS固件"
	exit 1
fi

[ ! -d "/run/pass" ] && mkdir -p /run/pass
touch /run/pass/$(basename "$0").pass
exit 0