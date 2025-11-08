#!/bin/bash
path=$(pwd)



echo "开始升级UFS"
cd bin/hwemerffu
./hwemerffu
res=$(./hwemerffu)
if [[ $res =~ 'is upper then fwBin' ]] || [[ $res =~ 'no need to update' ]]
then
	echo $res
else
	exit 1
fi


cd $path

touch pass/$(basename "$0").pass
exit 0