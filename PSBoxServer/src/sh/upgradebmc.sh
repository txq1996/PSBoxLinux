#!/bin/bash


SN=$(cat SN)
path=$(pwd)

rm -rf re
code=$(curl -s -o re -w "%{http_code}" -X "GET" "http://10.1.1.200:5010/api/mes/sn?SN=$SN" -H "accept: */*")
if [[ $code  != '200' ]] 
then
        cat re
        echo "MES SN验证失败"
        exit 1
fi

echo "MES SN验证成功"
mtm=$(cat re | jq -r .mtm || exit 1)
echo "MTM:$mtm"

code=$(curl -s -o MTMINFO -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/mtm?PN=$mtm" -H 'accept: */*')
MTMINFO=$(cat MTMINFO)
if [[ $code  != '200' ]] 
then
        echo "MTM信息读取错误"
        echo $MTMINFO
        rm -rf MTMINFO
        exit 1
fi

MTMINFO=$(cat MTMINFO)
echo "MTM信息读取成功，开始读取productModel"

#读取
SP=$(cat MTMINFO | jq .productModel -r)


echo "productModel:$SP"

if [[ $SP =~ 'HuaKun DT618C B1' ]]
then
    echo "开始upgrade_bmc_v4-zh"
    cd upgrade_bmc_v4-zh/upgrade_bmc_v4
    ./auto_upgrade.sh

elif [[ $SP =~ 'HuaKun AT600W (DT)' ]]
then
    echo "开始upgrade_bmc_v4-en"
    cd upgrade_bmc_v4-en/upgrade_bmc_v4
    ./auto_upgrade.sh

else
    echo "$SP 不在支持列表中"
    exit 1
fi