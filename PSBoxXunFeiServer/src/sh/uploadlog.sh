#!/bin/bash
SN=$(cat SN)

code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES SN验证失败"
	exit 1
fi


dmidecode -s system-serial-number | grep "$SN"
if [[ $? -eq 0 ]]
	then
	echo "SN校验失败 $SN"
else
	SS=$SN
	echo "开始写入SS:$SS"
	ipmitool raw 0x30 0x90 0x05 0x02 0x03 0x04 0x00 0x0a
	ipmitool raw 0x30 0x90 0x04 0x02 0x03 0x04 0x00 $(printf "0x%02x\n" "${#SS}") $(echo -n "$SS" | od -A n -t x1 -v | sed -e 's/^ *//' -e '/^$/d' -e 's/ / 0x/g' -e 's/^/0x/')
	ipmitool raw 0x30 0x90 0x06 0x02 0xAA

	SM="IFLYTEK INTELLIGENT"
	echo "开始写入SM:$SM"
	ipmitool raw 0x30 0x90 0x05 0x02 0x03 0x00 0x00 0x0a
	ipmitool raw 0x30 0x90 0x04 0x02 0x03 0x00 0x00 $(printf "0x%02x\n" "${#SM}") $(echo -n "$SM" | od -A n -t x1 -v | sed -e 's/^ *//' -e '/^$/d' -e 's/ / 0x/g' -e 's/^/0x/')
	ipmitool raw 0x30 0x90 0x06 0x02 0xAA

	echo "写入完成，系统即将重启"
	awk -F. '{print $1}' /proc/uptime > TestLog/BurnInLog/$(date +%Y%m%d%H%M%S)
	touch FlagRecordBurnInTime
	sync
	reboot
	exit 1
fi





mkdir -p TestLog
filename=TestLog/$(date +%Y%m%d%H%M%S).png
import -window root "$filename"
if [ ! -e "$filename" ]; then
   scrot "$filename"
fi
if [ ! -e "$filename" ]; then
   echo "截图错误"
   exit 1
fi

rm -rf TestLog.zip
zip -q TestLog.zip TestLog/ -r || exit 1
code=$(curl -s -o re -w "%{http_code}" -X "POST" "http://10.1.1.200:5010/api/testlog/uploadfile?KEY=652605571&SN=$SN" -H "accept: */*" -H "Content-Type: multipart/form-data" -F "File=@TestLog.zip;type=application/zip")
if [[ $code  != '200' ]] 
then
	cat re
	echo "测试截图上传错误"
	exit 1
fi
echo "测试截图上传成功"



CPU=$(dmidecode -s processor-version)
RAM=$(dmidecode -t memory |sed 's/^[[:space:]]*//'| grep -Ev 'No Module Installed|Not Specified'| grep -E '^Locator|^Size' | awk '{if (NR%2) printf "内存 "$0 " "; else print $0;}')
DISK=$(lsblk -ndo NAME,SIZE,PATH,MODEL)
BASEBOARD=$(echo "主板 型号:`dmidecode -s baseboard-product-name` 制造商:`dmidecode -s baseboard-manufacturer`")
GPU=$(lshw -quiet -class display -json | jq -r '.[] | "显卡 型号:\(.product) 驱动:\(.configuration.driver)"')
NET=$(lshw -quiet -class network -json | jq -r '.[] | "网卡 型号:\(.product) \(.logicalname)  驱动:\(.configuration.driver)"')
OS=$(echo "系统 版本:`cat /etc/issue|xargs echo -n` 内核:`uname -r|xargs echo -n` 计算机名:`uname -n|xargs echo -n`")
SSN=$(dmidecode -t1 | grep "Serial Number" )
SMART=""
MAC=$(ifconfig | grep -o  "[a-f0-9A-F]\\([a-f0-9A-F]\\:[a-f0-9A-F]\\)\\{5\\}[a-f0-9A-F]" | sed 's/:/-/g')
smartctl=smartctl
if [[ $mf =~ 'LOONGSON' ]]&&[[ $os =~ 'LOONGNIX' ]];then
    smartctl=bin/loongnix/smartctl
fi
for line in $($smartctl --scan | awk '{printf $1 "\n"}')
do
	power_Conut=$($smartctl -a $line -j | jq .power_cycle_count)
	power_Time=$($smartctl -a $line -j | jq .power_on_time.hours)
	SMART="$SMART\n硬盘$line 使用次数:$power_Conut次 使用时间:$power_Time时"
done



declare -u os=`cat /etc/issue | xargs`
echo "" > /tmp/oscdkey
if [[ $os =~ 'UNIONTECH' ]] || [[ $os =~ 'UOS' ]]
then
	info=`uos-activator-cmd`
	if [[ $info =~ '未激活' ]] || [[ $info =~ '试用期' ]]
	then
		echo "UOS 未激活/试用期"
	else
		uos-activator-cmd | grep '序列号' > /tmp/oscdkey
		
	fi
elif [[ $os =~ 'KYLIN' ]]
then
	info=`kylin_activation_check`
	if [[ $info =~ '未被激活' ]] || [[ $info =~ '试用期' ]] || [[ $info =~ 'LICENSE检测失败' ]]
	then
		echo "KOS 未激活/试用期"
	else
		kylin_activation_check > /tmp/oscdkey
		
	fi
else
	echo "不支持的操作系统"
fi



#密钥
secretKey=$(cat /tmp/oscdkey)
#硬件信息
hardwareInformation="CPU:$CPU\n$RAM\n硬盘:$DISK\n$BASEBOARD\n$GPU\n$NET\n$MAC\n$SSN"
#软件信息
softwareInformation=$OS
#硬件健康状态
hardwareHealthStatus=$SMART



TestLog="{ \"secretKey\": \"$secretKey\", \"hardwareInformation\": \"$hardwareInformation\",\"softwareInformation\": \"$softwareInformation\", \"hardwareHealthStatus\":\"$hardwareHealthStatus\"}"
echo $TestLog > /tmp/testlog.json

code=$(curl -s -o re -w "%{http_code}" -X 'POST' "http://10.1.1.200:5010/api/testlog/uploadlog?KEY=652605571&SN=$SN"  -H 'accept: */*'  -H 'Content-Type: application/json'  -d '@/tmp/testlog.json')
if [[ $code  != '200' ]] 
then
	cat re
	echo "MES测试日志上传错误"
	exit 1
fi
echo "MES测试日志上传成功"
exit 0