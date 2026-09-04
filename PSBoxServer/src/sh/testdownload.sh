#!/bin/bash
CheckNum=4
PassNum=0
Pass=-1

echo "测试网卡数量:$CheckNum 开始读取网卡信息..."
netcards=$(ip -4 addr show | awk '/^[0-9]+:/ {iface=$2; gsub(":","",iface)} /inet / {split($2,a,"/"); print iface"="a[1]}'  | grep -Ev 'docker|veth|lo|null|enp125s0f2|enp125s0f6' )
FindNum=$(echo "$netcards" | wc -l)
echo "$netcards"

if [[ $FindNum -lt $CheckNum ]]
then
        echo "以获取到IP数量$FindNum，测试条件不满足"
        exit 1
fi
echo "以获取到IP数量:$FindNum ，测试条件满足，开始测试"


for netcard in $netcards
do
        ip=$(echo $netcard | awk -F '=' '{print $2}')
        echo "开始测试 $netcard $ip"
        file=tmp-$(LC_ALL=C tr -dc 'A-Z0-9' < /dev/urandom | head -c 8)
        start_time=$(date +%s)
        curl --max-time 35 --interface "$ip" --connect-timeout 3 -# -o $file http://10.1.1.200:8080/chfs/shared/SHARE/Release/Linux/TestFile/2GB?download=1
        if [[ $? -eq 0 ]]
        then
                end_time=$(date +%s)
                echo "$netcard 测试完成：用时：$(($end_time - $start_time))秒"
                rm -rf tmp-*
                PassNum=$(($PassNum + 1))
        else
                echo "$netcard 测试失败"
                rm -rf tmp-*
                exit 1
        fi

done


if ((PassNum >= CheckNum)); then
        echo "网卡传输测试通过:  $PassNum / $CheckNum"
        Pass=0
else
        echo "网卡传输测试失败: $PassNum / $CheckNum"
fi

exit $Pass