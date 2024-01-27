#!/bin/sh


### Huawei
password=`cat passwd`
echo $password | sudo -S cat /proc/msp/chip_temperature | awk -F ':' '{print $2}'|xargs echo -n
exit 0

### Other
sensors | grep -E 'Core|CPU' |awk '{print $3}' | sed 's/[,+°C]//g'|awk -F '.' '{print $1}'|head -n 1|xargs echo -n
