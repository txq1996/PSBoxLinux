#!/bin/bash
# 定义目标最低版本
TARGET_VER="3.5.22.32"
# 获取本地版本
res=$(dmidecode -t11 | grep 'String 6: ' | awk -F 'String 6:' '{print $2}' | xargs)
echo "本机版本:$res 目标版本>= $TARGET_VER"


# 使用 sort -V (Version Sort) 进行比较
if [ "$(printf '%s\n%s' "$TARGET_VER" "$res" | sort -V | head -n1)" = "$TARGET_VER" ]; then
    echo "符合要求，测试通过"
else
    echo "当前版本 $res 过低，需要升级HISI固件"
    exit 1
fi


[ ! -d "/run/pass" ] && mkdir -p /run/pass
touch "/run/pass/$(basename "$0").pass"
exit 0