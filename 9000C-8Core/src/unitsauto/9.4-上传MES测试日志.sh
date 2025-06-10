#!/bin/bash
SN=$(cat SN)
SNINFO=$(cat SNINFO)

CPU=$(dmidecode -t processor | grep Version | head -n 1 | sed 's/Version//;s/://;s/：//' | xargs)
RAM=$(dmidecode -t memory |sed 's/^[[:space:]]*//'| grep -Ev 'No Module Installed|Not Specified'| grep -E '^Locator|^Size' | awk '{if (NR%2) printf "内存 "$0 " "; else print $0;}')
DISK=$(lsblk -ndo NAME,SIZE,PATH,MODEL)
BASEBOARD=$(echo "主板 型号:`dmidecode -s baseboard-product-name` 制造商:`dmidecode -s baseboard-manufacturer`")
GPU=$(lshw -quiet -class display -json | jq -r '.[] | "显卡 型号:\(.product) 驱动:\(.configuration.driver)"')
NET=$(lshw -quiet -class network -json | jq -r '.[] | "网卡 型号:\(.product) \(.logicalname)  驱动:\(.configuration.driver)"')
OS=$(echo "系统 版本:`cat /etc/issue|xargs echo -n` 内核:`uname -r|xargs echo -n` 计算机名:`uname -n|xargs echo -n`")
SMART=""
MAC=$(ifconfig | grep -o  "[a-f0-9A-F]\\([a-f0-9A-F]\\:[a-f0-9A-F]\\)\\{5\\}[a-f0-9A-F]" | sed 's/:/-/g')

for line in `smartctl --scan | grep -Ev '/dev/sda|/dev/sdb|/dev/sdc|/dev/sdd' | awk '{printf $1 "\n"}'`
do
	power_Conut=`smartctl -a $line -j | jq .power_cycle_count`
	power_Time=`smartctl -a $line -j | jq .power_on_time.hours`
	SMART="$SMART\n硬盘$line 使用次数:$power_Conut次 使用时间:$power_Time时"
done

RunInfo=$(cat /tmp/psboxtitle)
#密钥
secretKey=""
#硬件信息
hardwareInformation="CPU:$CPU\n$RAM\n硬盘:$DISK\n$BASEBOARD\n$GPU\n$NET\n$MAC"
#软件信息
softwareInformation=$OS
#硬件健康状态
hardwareHealthStatus="$SMART\n$RunInfo"



TestLog="{ \"secretKey\": \"$secretKey\", \"hardwareInformation\": \"$hardwareInformation\",\"softwareInformation\": \"$softwareInformation\", \"hardwareHealthStatus\":\"$hardwareHealthStatus\"}"
echo $TestLog > /tmp/testlog.json

code=$(curl -s -o re -w "%{http_code}" -X 'POST' "http://10.1.1.200:5010/api/testlog/uploadlog?KEY=652605571&SN=$SN"  -H 'accept: */*'  -H 'Content-Type: application/json'  -d '@/tmp/testlog.json')
if [[ $code  != '200' ]] 
then
	cat re
	echo "测试日志上传错误"
	exit 1
fi
echo "测试日志上传成功"
touch pass/$(basename "$0").pass
exit 0