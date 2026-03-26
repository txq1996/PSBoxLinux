#!/bin/bash

bash sh/sysinfo.sh > 首件信息.txt
echo "首件信息生成完成，请复制信息维护到首件信息"
realpath 首件信息.txt
touch pass/$(basename "$0").pass

exit 0
