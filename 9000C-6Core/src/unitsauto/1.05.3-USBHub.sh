#!/bin/bash
res0411=$( (lsusb -v -d 0bda:0411 | grep bcdDevice | wc -l)  2>/dev/null)
res04112=$(usb-devices | grep -4i 'product=usb.*hub' | grep 'Vendor=0bda ProdID=0411' | wc -l)


res5411=$( (lsusb -v -d 0bda:5411 | grep bcdDevice | wc -l)  2>/dev/null)
res54112=$(usb-devices | grep -4i 'product=usb.*hub' | grep 'Vendor=0bda ProdID=5411' | wc -l)


echo -n "本地USB 3.0: $res0411"
echo -n "    "
echo "厂商USB 3.0: $res0411"

echo -n "本地USB 2.0: $res5411"
echo -n "    "
echo "厂商USB 2.0: $res54112"


if [[ $res0411 != $res04112 ]] 
then
	exit 1
fi

if [[ $res5411 != $res54112 ]] 
then
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0