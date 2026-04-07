#!/bin/bash

TOOL="bin/HuaweiECtool/HuaweiECtool"

# ===== 通用检测函数 =====
check_speed() {
    local min=$1
    local max=$2

    speed=$($TOOL /fan /get_speed:1)
    echo "当前转速:$speed  (范围:$min-$max)"

    if [[ "$speed" -ge "$min" && "$speed" -le "$max" ]]; then
        return 0
    else
        return 1
    fi
}

# ===== 单档测试（带复检）=====
test_stage() {
    local target=$1
    local min=$2
    local max=$3

    echo "设置转速: $target [$min-$max]"

    res=$($TOOL /fan /set_speed:1,$target)
    echo "设置结果[$res]"
    [[ $res != "pass" ]] && return 1

    # 第一次检测（等待5秒稳定）
    sleep 5
    if check_speed $min $max; then
        return 0
    fi

    # 复检
    echo "首次检测失败，6秒后复检..."
    sleep 6

    if check_speed $min $max; then
        echo "复检通过"
        return 0
    else
        echo "复检失败"
        return 1
    fi
}

# ===== 主流程 =====

res=$($TOOL /fan /enter)
echo "进入风扇测试模式[$res]"
if [[ $res != "pass" ]]; then
    exit 1
fi

# 低速：1300 ±400 → 900~1700
test_stage 1300 900 1700 || exit 1

# 中速：2100 ±500 → 1600~2600
test_stage 2100 1600 2600 || exit 1

# 高速：2700 ±500 → 2200~3200
test_stage 2700 2200 3200 || exit 1

res=$($TOOL /fan /exit)
echo "退出风扇测试模式[$res]"
if [[ $res != "pass" ]]; then
    exit 1
fi

touch pass/$(basename "$0").pass
exit 0