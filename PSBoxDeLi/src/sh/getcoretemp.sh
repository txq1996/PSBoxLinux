#!/bin/bash
# 根据CPU制造商获取CPU温度，写入到/tmp/psboxcpucoretemp




# 1. 优先清理旧的温度缓存
rm -f /tmp/psboxcpucoretemp


if [ -f "/sys/class/thermal/thermal_zone0/temp" ]; then
    temp=$(cat /sys/class/thermal/thermal_zone0/temp)
    echo $((temp / 1000)) > /tmp/psboxcpucoretemp
    exit 0
fi


# 2. 获取CPU制造商信息
if [[ -f /tmp/psbox-cpumf ]]
then
    declare -u mf=$(cat /tmp/psbox-cpumf)
else
    declare -u mf=$(dmidecode -s processor-manufacturer | uniq | head -n 1)
    echo "$mf" > /tmp/psbox-cpumf
fi

# 3. 根据厂商执行不同逻辑
# Intel 或 兆芯
if [[ $mf =~ 'INTEL' ]] || [[ $mf =~ 'ZHAOXIN' ]]
then
    sensors -j | jq '. | to_entries' | jq '.[] | select(.key|test("isa"))' | grep -E 'temp0_input|temp1_input|temp2_input|temp3_input|temp4_input' | head -n 1 | awk '{print $2}' | sed 's/[,+°C]//g' | xargs echo -n > /tmp/psboxcpucoretemp
    exit 0

# 飞腾
elif [[ $mf =~ 'PHYTIUM' ]]
then
    sensors -j | jq '. | to_entries' | jq '.[] | select(.key|test("rs-isa"))' | grep -E 'temp0_input|temp1_input|temp2_input|temp3_input|temp4_input' | head -n 1 | awk '{print $2}' | sed 's/[,+°C]//g' | xargs echo -n > /tmp/psboxcpucoretemp
    exit 0

# 龙芯
elif [[ $mf =~ 'LOONGSON' ]]
then
    awk '{printf "%d\n", $1/1000}' /sys/class/thermal/thermal_zone0/temp  | xargs echo -n > /tmp/psboxcpucoretemp
    #sensors -j | jq '. | to_entries' | jq '.[] | select(.key|test("cpu"))' | grep -E 'temp0_input|temp1_input|temp2_input|temp3_input|temp4_input' | head -n 1 | awk '{print $2}' | sed 's/[,+°C]//g' | xargs echo -n > /tmp/psboxcpucoretemp
    exit 0

# 海思 或 华为 (使用文件2的ECtool方式)
elif [[ $mf =~ 'HISILICON' ]] || [[ $mf =~ 'HUAWEI' ]]
then
    # 状态锁检查：避免重复调用 /enter
    if [[ ! -f /tmp/.huawei_ec_initialized ]]; then
        bin/HuaweiECtool/HuaweiECtool /thermal /enter > /dev/null 2>&1
        touch /tmp/.huawei_ec_initialized
    fi
    
    temp=$(bin/HuaweiECtool/HuaweiECtool /thermal /get_adc:5 | awk -F : '{print $2}')
    if [[ -n $temp ]]; then
        result=$((temp / 1000))
        echo -n $result > /tmp/psboxcpucoretemp
        exit 0
    else
        # 如果ECtool读取失败，尝试回退到盘古路径（可选）
        cat /proc/msp/chip_temperature | awk -F ':' '{print $2}' | xargs echo -n > /tmp/psboxcpucoretemp
        exit 0
    fi

# AMD
elif [[ $mf =~ 'ADVANCED MICRO DEVICES' ]]
then
    sensors | grep -E 'Tctl|Tdie|edge' | head -n 1 | awk '{print $2}' | sed 's/[,+°C]//g' | xargs echo -n > /tmp/psboxcpucoretemp
    exit 0

# 海光
elif [[ $mf =~ 'HYGON' ]]
then
    sensors -j | jq '. | to_entries' | jq '.[] | select(.key|test("pci"))' | grep -E 'temp0_input|temp1_input|temp2_input|temp3_input|temp4_input' | head -n 1 | awk '{print $2}' | sed 's/[,+°C]//g' | xargs echo -n > /tmp/psboxcpucoretemp
    exit 0

# 未知厂商
else
    echo "读取失败: [$mf] 不在支持列表中"
    exit 1
fi

exit 1