res=$(lsblk -Jdo NAME,SIZE,PATH,MODEL | jq .[] | jq '[.[]|select((.name|contains("zram")|not) and (.size|endswith("M")|not))]' | jq -r '.[]|"\(.name)=\(.size)"')
#排除ZRAM UDISK DVD
default=default/disk
info=info/disk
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
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0