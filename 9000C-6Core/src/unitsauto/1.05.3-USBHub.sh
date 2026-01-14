#!/bin/bash
usb3=$( (lsusb -v -d 2dc0:3141 | grep bcdDevice | wc -l)  2>/dev/null)
usb3t=$(usb-devices | grep -4i 'product=usb.*hub' | grep 'Vendor=2dc0 ProdID=3141' | wc -l)


usb2=$( (lsusb -v -d 2dc0:2041 | grep bcdDevice | wc -l)  2>/dev/null)
usb2t=$(usb-devices | grep -4i 'product=usb.*hub' | grep 'Vendor=2dc0 ProdID=2041' | wc -l)


echo -n "本地USB 3.0: $usb3"
echo -n "    "
echo "厂商USB 3.0: $usb3t"

echo -n "本地USB 2.0: $usb2"
echo -n "    "
echo "厂商USB 2.0: $usb2t"


if [[ $usb3 != $usb3t ]] 
then
	exit 1
fi

if [[ $usb2 != $usb2t ]] 
then
	exit 1
fi

touch /run/pass/$(basename "$0").pass
exit 0