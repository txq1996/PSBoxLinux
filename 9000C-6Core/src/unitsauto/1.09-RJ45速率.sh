eth0=$(ip -br link show | awk '$2=="UP" && $1!="lo" && $1!~/@/ {print $1}' | grep -v docker |head -n 1)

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