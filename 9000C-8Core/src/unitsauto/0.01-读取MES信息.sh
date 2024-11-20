#!/bin/bash

if [ ! -f "SN" ]; then
	echo  "SN读取失败"
	exit 1
fi

SN=$(cat SN)
code=$(curl -s -o SNINFO -w "%{http_code}" -X 'GET' "http://10.1.1.200:5010/api/mes/sn?SN=$SN&KEY=652605571" -H 'accept: */*')
SNINFO=$(cat SNINFO)

if [[ $code  != '200' ]] 
then
	echo $SNINFO
	rm -rf SNINFO
	exit 1
fi

SNINFO=$(cat SNINFO)


#TODO
#根据PN或者SN从服务器下载机型信息模板和相关脚本到当前目录以实现 配置核对 升级固件 版本升级功能
#上传本机MAC和SN到后端，后续PXE启动后GRUB从HTTP调用配置文件 后端通过HTTP请求头=>IP>MAC=>SN=>机型信息 下发对应GRUB配置文件，实现安装不同OS
echo "信息读取成功,写入SNINFO"

touch pass/$(basename "$0").pass
exit 0