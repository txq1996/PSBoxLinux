eth0=$(ip -o link show | awk -F': ' '{print $2}' | grep 'en' | head -n 1)

res=$(ethtool $eth0 | grep Speed| awk  '{print $2}')



if [[ $res =~ '1000Mb/s' ]]
then
	echo "网卡速率检测通过$res"

else
	echo "网卡速率检测失败$res"
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0