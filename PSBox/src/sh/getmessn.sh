#!/bin/bash

# --- 配置参数 ---
API_URL="http://10.1.1.200:5010/api/mes/barcode"
MIN_DISK_SIZE=$((64 * 1024**3)) # 64GB

# 定义统一的调用函数：减少冗余代码
# 参数 $1: 用于日志显示的标签, $2: 拼接好的 SN 字符串
call_mes_api() {
    local label=$1
    local barcode_str=$2
    
    echo "开始根据${label}读取 MES SN: $barcode_str"
    
    # 直接发送请求，通过变量获取 HTTP 状态码和 Body
    # 使用 -w 格式化输出，将状态码放在最后一行
    local response=$(curl -s -X 'GET' "${API_URL}?BarCode=${barcode_str}" -H 'accept: */*' -w "\n%{http_code}")
    local http_code=$(echo "$response" | tail -n1)
    local body=$(echo "$response" | sed '$d') # 删除最后一行（即状态码）

    if [[ "$http_code" == "200" && -n "$body" ]]; then
        echo -n "$body"> SN
        echo "根据${label}读取成功"
        cat SN
        return 0
    fi
    
    echo "${label}读取失败 (HTTP: $http_code)"
    return 1
}

# 1. 尝试主板 SN (System + Baseboard)
SN1=$(dmidecode -s system-serial-number 2>/dev/null | xargs)
SN2=$(dmidecode -s baseboard-serial-number 2>/dev/null | xargs)

# 过滤空值并用 | 拼接
MB_SNS=$(echo "$SN1|$SN2" | sed 's/^|//; s/|$//')

if [[ -n "$MB_SNS" ]]; then
    if call_mes_api "主板" "$MB_SNS"; then
        exit 0
    fi
fi

# 2. 尝试硬盘 SN
# 批量获取符合条件的硬盘 SN，去重后用 | 拼接成一个字符串
DISK_SNS=$(lsblk -J -b -d -o SERIAL,SIZE | jq -r --argjson min "$MIN_DISK_SIZE" '.blockdevices[] | select(.size | tonumber > $min) | .serial' | grep -v "null" | uniq | paste -sd "|" -)

if [[ -n "$DISK_SNS" ]]; then
    if call_mes_api "硬盘" "$DISK_SNS"; then
        exit 0
    fi
fi

# 3. 最终结果
echo "未发现匹配的 MES SN"
exit 1