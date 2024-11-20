#!/bin/bash
#根据CPU制造商 获取CPU温度,写入到/tmp/psboxcpucoretemp
rm -rf /tmp/psboxcpucoretemp
if [[ -f /tmp/psbox-cpumf ]]
then
    declare -u mf=$(cat /tmp/psbox-cpumf)
else
	declare -u mf=$(dmidecode -s processor-manufacturer)
	echo $mf > /tmp/psbox-cpumf
fi


#Intel
if [[ $mf =~ 'INTEL' ]] 
then
	sensors -j | jq '. | to_entries' | jq '.[] | select(.key|test("isa"))'| grep -E 'temp0_input|temp1_input|temp2_input|temp3_input|temp4_input' | head -n 1| awk '{print $2}' | sed 's/[,+°C]//g'| xargs echo -n > /tmp/psboxcpucoretemp
 	exit 0
#海思
elif [[ $mf =~ 'HISILICON' ]] || [[ $mf =~ 'HUAWEI' ]]
then
	bin/HuaweiECtool/HuaweiECtool /thermal /enter > /dev/null
	temp=$( bin/HuaweiECtool/HuaweiECtool /thermal /get_adc:5 |awk -F : '{print $2}')
	result=$((temp / 1000))
	echo $result> /tmp/psboxcpucoretemp
	exit 0
#飞腾
elif [[ $mf =~ 'PHYTIUM' ]] 
then
	sensors -j | jq '. | to_entries' | jq '.[] | select(.key|test("rs-isa"))'| grep -E 'temp0_input|temp1_input|temp2_input|temp3_input|temp4_input' | head -n 1| awk '{print $2}' | sed 's/[,+°C]//g'| xargs echo -n > /tmp/psboxcpucoretemp
 	exit 0
#龙芯
elif [[ $mf =~ 'LOONGSON' ]] 
then
	sensors -j | jq '. | to_entries' | jq '.[] | select(.key|test("cpu"))'| grep -E 'temp0_input|temp1_input|temp2_input|temp3_input|temp4_input' | head -n 1| awk '{print $2}' | sed 's/[,+°C]//g'| xargs echo -n > /tmp/psboxcpucoretemp
 	exit 0
#兆芯
elif [[ $mf =~ 'ZHAOXIN' ]] 
then
	sensors -j | jq '. | to_entries' | jq '.[] | select(.key|test("isa"))'| grep -E 'temp0_input|temp1_input|temp2_input|temp3_input|temp4_input' | head -n 1| awk '{print $2}' | sed 's/[,+°C]//g'| xargs echo -n > /tmp/psboxcpucoretemp
 	exit 0
#华为盘古
elif [[ $mf =~ 'HUAWEI' ]] 
then
	cat /proc/msp/chip_temperature | awk -F ':' '{print $2}'|xargs echo -n > /tmp/psboxcpucoretemp
 	exit 0

#AMD
elif [[ $mf =~ 'ADVANCED MICRO DEVICES' ]] 
then
	sensors | grep -E 'Tctl|Tdie|edge' | head -n 1 | awk '{print $2}' | sed 's/[,+°C]//g'| xargs echo -n > /tmp/psboxcpucoretemp
 	exit 0

else
	echo "[$mf] not support"
	exit 1
fi

exit 1
