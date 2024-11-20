#!/bin/bash

hwclock --set --date="6/14/24 14:16:59" || exit 1
hwclock --show || exit 1
hwclock --systohc --localtime || exit 1

ntpdate 10.1.1.200 || exit 1


touch pass/$(basename "$0").pass

exit 0
