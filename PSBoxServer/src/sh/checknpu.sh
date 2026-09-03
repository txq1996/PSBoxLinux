#!/bin/bash
Pass=0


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
MODEL="1234567890"

if [[ $SP =~ 'HuaKun DT618C B1' ]]
then
    MODEL="910B4"
elif [[ $SP =~ 'HuaKun AT600W (DT)' ]]
then
    MODEL="A2G4"
else
    echo "$SP 不在支持列表中"
    exit 1
fi




echo "CEHCK NPU NAME:$MODEL"

npu-smi info >/tmp/npuresult

cat /tmp/npuresult
if [ $? -ne 0 ]; then
	cat /tmp/npuresult
	echo "命令执行失败"
	exit 1
fi


num=$(cat /tmp/npuresult | grep -E $MODEL | wc -l)
if [ $num -ne 2 ]; then
	echo "数量校验失败,检查NPU数量，驱动是否安装正确，正确NPUNAME:$MODEL"
	exit 1
fi

echo "校验成功 数量:$num"


result=$(npu-smi info -t board -i 1  | grep Version;npu-smi info -t board -i 2  | grep Version)
echo  $result
num=$(echo -e $result | grep -o '25.5.1'  | wc -l)
if [ $num -eq 2 ]; then
	echo "驱动校验成功"
else
	echo "驱动校验失败"
	exit -1
fi
num=$(echo -e $result | grep -o '7.8.0.6.201'  | wc -l)
if [ $num -eq 2 ]; then
	echo "固件校验成功"
else
	echo "固件校验失败,开始升级固件"
    sleep "2"

    if [[ $MODEL =~ '910B4' ]]
    then
        bin/Ascend-hdk-910b-npu-firmware_7.8.0.6.201.run --upgrade
    elif [[ $MODEL =~ 'A2G4' ]]
    then
        bin/HKZY-A2G-npu-HK-firmware_7.8.0.6.201.run  --upgrade
    else
        echo "$MODEL 不在支持列表中"
        exit 1
    fi

	echo "固件升级完成，请检查升级结果，并重新测试"
    sleep "2"

	exit -1
fi




exit 0