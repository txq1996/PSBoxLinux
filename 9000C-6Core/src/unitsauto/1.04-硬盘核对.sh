res=$(lsblk -Jdo NAME,SIZE,PATH,MODEL | jq .[] | jq '[.[]|select((.name|contains("zram")|not) and (.size|endswith("M")|not))]' | jq -r '.[]|"\(.name)=\(.size)"')

#支持四舍五入读取硬盘 忽略32G以下硬盘
#lsblk -J -b -d -o SIZE,NAME | jq .blockdevices | jq -r 'map(select(.size >= 32*1024*1024*1024) | .name + "=" + (.size/(1024*1024*1024)+0.499 | floor | tostring) + "G") | join(";")'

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



if diff <(echo $res) <(echo $bom) > /dev/null; 
then
	echo "BOM :$bom"
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0
