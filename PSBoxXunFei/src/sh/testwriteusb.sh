#!/bin/bash

TMPTestFile="/tmp/tmptestfile.testfile"
rwpath=$(find /media  -maxdepth 3 -type d | grep '255B2D30F15B8883E6CC2974A6C9CDAA') 
if [ $? -ne 0 ]; then
    echo "未找到测试设备，请在USB设备中建立255B2D30F15B8883E6CC2974A6C9CDAA目录再试"
    exit 1
fi
TestFileName="$rwpath/$(date +%Y%m%d%H%M%S).testfile"


dd if=/dev/urandom of=$TMPTestFile bs=10M count=1 > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "测试文件生成失败"
    exit 1
fi
md5=$(md5sum $TMPTestFile | awk '{print $1}')
echo "测试文件生成完成:md5:$md5;开始写入$TestFileName"
cp $TMPTestFile $TestFileName
if [ $? -ne 0 ]; then
    echo "写入失败"
    exit 1
fi

echo "写入成功,开始读取测试"


if [[ $(md5sum "$TestFileName" | awk '{print $1}') == $md5 ]]; then
	echo "MD5校验成功"
else 
	echo "MD5校验失败"
	exit 1
fi


(zenity --info --text="请将Type-C翻面，然后点击确定开始下一轮测试" --width=400 --height=200) 2>/dev/null 

TMPTestFile="/tmp/tmptestfile.testfile"
rwpath=$(find /media  -maxdepth 3 -type d | grep '255B2D30F15B8883E6CC2974A6C9CDAA') 
if [ $? -ne 0 ]; then
    echo "未找到测试设备，请在USB设备中建立255B2D30F15B8883E6CC2974A6C9CDAA目录再试"
    exit 1
fi
TestFileName="$rwpath/$(date +%Y%m%d%H%M%S).testfile"


dd if=/dev/urandom of=$TMPTestFile bs=10M count=1 > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "测试文件生成失败"
    exit 1
fi
md5=$(md5sum $TMPTestFile | awk '{print $1}')
echo "测试文件生成完成:md5:$md5;开始写入$TestFileName"
cp $TMPTestFile $TestFileName
if [ $? -ne 0 ]; then
    echo "写入失败"
    exit 1
fi

echo "写入成功,开始读取测试"


if [ $(md5sum "$TestFileName" | awk '{print $1}') == $md5 ]; then
	echo "MD5校验成功"
else 
	echo "MD5校验失败"
	exit 1
fi

exit 0