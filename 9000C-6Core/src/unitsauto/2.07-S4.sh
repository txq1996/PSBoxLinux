#!/bin/bash

#休眠次数
total=5



swap_total=$(LC_ALL=C free -m | grep Swap | awk '{print $2}')
#大于8000M SWAP则不配置
if [ "$swap_total" -gt 8000 ]; then
    echo "SWAP 大于 8000M，当前值为: ${swap_total}M"
else
	#配置SWAP
	SWAPFILE=/swap.img
	GRUBFILE=/boot/efi/EFI/BOOT/grub.cfg

	# 检查 /swap.img 是否存在
	if [ ! -f $SWAPFILE ]; then
	    echo "创建 swap 文件..."
	    dd if=/dev/zero of=$SWAPFILE bs=1G count=16  # 创建一个 16GB 的 swap 文件
		chmod 0600 $SWAPFILE  # 设置正确的权限
	  mkswap $SWAPFILE  # 将文件格式化为 swap
	fi

	# 检查 /swap.img 是否已经激活为 swap
	if ! swapon --show | grep -q $SWAPFILE; then
		echo "激活 swap..."
		swapon $SWAPFILE  # 激活 swap 文件
	fi

	# 检查是否已经写入到 /etc/fstab 以便系统启动时自动加载
	if ! grep -q "$SWAPFILE" /etc/fstab; then
		echo "在 /etc/fstab 中添加 $SWAPFILE 以便系统启动时自动加载 swap..."
		echo "$SWAPFILE swap swap defaults 0 0" | sudo tee -a /etc/fstab
	fi

	#修改GRUB
	mount -o rw,remount /boot/efi
	disk=$(mount | grep ' on / '| awk '{print $1}')
	uuid=$(blkid -s PARTUUID -o value $disk)
	offset=$(filefrag -v $SWAPFILE | awk 'NR==4 {print $4}' | sed 's/\.*$//')

	if grep -q "resume=PARTUUID=$uuid" $GRUBFILE && grep -q "resume_offset=$offset" $GRUBFILE ; 
	then
		echo "SWAP配置校验完成，开始S4测试"
	else
		sed -i "s/\(resume=PARTUUID=\)[^ ]*/\1${uuid}/" $GRUBFILE 
		if [[ $? != '0' ]] 
		then
			echo "GRUB配置修改错误"
			exit 1
		fi
		sed -i "s/\(resume_offset=\)[^ ]*/\1${offset}/" $GRUBFILE
		if [[ $? != '0' ]] 
		then
			echo "GRUB配置修改错误"
			exit 1
		fi




		echo "SWAP配置完成，重启后生效，系统即将重启"
		sleep 10
		reboot
		sleep 10
		exit 1
	fi
fi





#S4测试

count=0

while :; do
	# 倒计时总秒数
	echo "5秒后开始[$((count + 1))/$total]次S4测试"
	sleep 5

	res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /enter)
	echo "进入cold boot 模式[$res]"
	if [[ $res != 'pass' ]] 
	then
		exit 1
	fi
	sleep 0.3

	res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /mode)
	echo "检查cold boot 模式[$res]"
	if [[ $res != 'test mode' ]] 
	then
		exit 1
	fi
	sleep 0.3

	res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /s4time:120)
	echo "设置休眠时间120秒[$res]"
	if [[ $res != 'pass' ]] 
	then
		exit 1
	fi
	sleep 0.3

	res=$(bin/HuaweiECtool/HuaweiECtool  /coldboot /get_time)
	echo "查询设置的休眠时间[$res]"
	if [[ $res != '120' ]] 
	then
		exit 1
	fi

	sleep 3
	echo "开始S4"
	systemctl hibernate
	if [[ $? != '0' ]] 
	then
		echo "休眠失败，测试终止。"
		exit 1
	fi
	echo "等待55秒..."
	sleep 55
	count=$((count + 1))
	echo "第$count次S4测试完成"
	if ((count >= total)); then
		break
	fi


done


res=$(bin/HuaweiECtool/HuaweiECtool /coldboot /exit)
echo "测试结束,退出cold boot 模式[$res]"
if [[ $res != 'pass' ]] 
then
	exit 1
fi

touch pass/$(basename "$0").pass
exit 0

