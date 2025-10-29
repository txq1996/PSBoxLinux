#eth0=$(cat /proc/net/dev | awk '{i++; if(i>2){print $1}}' | sed 's/^[\t]*//g' | sed 's/[:]*$//g' | grep -Ev 'lo|bond|vti0|sit0|ip6tnl0')
eth0=$(cat /proc/net/dev | awk '{i++; if(i>2){print $1}}' | sed 's/^[\t]*//g' | sed 's/[:]*$//g' | grep 'enxcc')

res=$(ethtool $eth0 | grep Speed| awk  '{print $2}')


echo "本机:$res"
echo $res > info/eth
bom=''
if [ -f 'default/eth' ]; then
	bom=$(cat default/eth)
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