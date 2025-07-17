#!/bin/bash
echo "开始第1次光驱读写测试"
bash sh/dvdrwtest.sh && echo "第1次光驱读写测试通过" && exit 0
echo "第1次光驱读写测试失败，开始第2次光驱读写测试"
bash sh/dvdrwtest.sh && echo "第2次光驱读写测试通过" && exit 0
