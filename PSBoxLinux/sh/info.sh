echo ______________处理器__________________
echo "型号:	`cat /proc/cpuinfo | grep 'model name' | awk -F ':' '{print $2}' | uniq |xargs echo -n`"
echo "线程:	`cat /proc/cpuinfo|grep 'processor'|wc -l|xargs echo -n`"
echo ______________主板__________________
echo "型号:	`dmidecode -t baseboard | grep 'Product Name' | awk -F ':' '{print $2}'|xargs echo -n`"
echo "制造商:	`dmidecode -t baseboard | grep 'Manufacturer' | awk -F ':' '{print $2}'|xargs echo -n`"
echo ______________BIOS__________________
echo "制造商:	`dmidecode -t bios | grep 'Vendor' | awk -F ':' '{print $2}'|xargs echo -n`"
echo "版本:	`dmidecode -t bios | grep 'Version' | awk -F ':' '{print $2}'|xargs echo -n`"
echo "时间:	`dmidecode -t bios | grep 'Release' | awk -F ':' '{print $2}'|xargs echo -n`"
echo ______________系统__________________
echo "版本:	`cat /etc/issue|xargs echo -n`"
echo "内核:	`uname -r|xargs echo -n`"
echo "计算机名:	`uname -n|xargs echo -n`"
echo ______________内存__________________
echo "`dmidecode -t memory | grep  -E '	Speed|	Manufacturer|	Size' | grep -v 'None'|grep -v 'Unknown' |grep -v 'No Module Installed'| grep -v 'Not'|sed 's/^[[:space:]]*//'`"
echo "SWAP:	`cat /proc/meminfo | grep 'SwapTotal' | awk -F ':' '{print $2}'|xargs echo -n`"
echo ______________硬盘__________________
echo "`sudo fdisk -l | grep -E "/dev/sd|/dev/nv|model"`"
echo ______________显卡__________________
echo "`lspci | grep VGA`"
echo ______________网卡__________________
echo "`lspci | grep Eth`"
echo ______________蓝牙__________________
echo "`lspci | grep Bluetooth`"
echo "`lsusb | grep Bluetooth`"
echo ______________软件__________________
echo "`ls /usr/share/applications/ | grep .desktop`"
