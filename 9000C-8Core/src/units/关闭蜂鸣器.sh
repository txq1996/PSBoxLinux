#!/bin/bash

pkill zenity
#关闭蜂鸣器

bin/HuaweiECtool/HuaweiECtool /buzzer /enter
bin/HuaweiECtool/HuaweiECtool /buzzer /set:not_vocalize
