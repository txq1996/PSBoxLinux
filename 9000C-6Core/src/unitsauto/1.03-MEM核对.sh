res=$(dmidecode -t memory  | sed 's/^[[:space:]]*//' | grep -E '^Size：|^Size:' | grep -Ev 'No Module Installed|Not Specified' | sed 's/Size/容量/' |awk '{if (NR%2) printf "内存 "$0 " "; else print $0;}')
default=default/mem
info=info/mem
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