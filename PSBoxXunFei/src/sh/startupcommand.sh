#!/bin/bash
mkdir -p TestLog
rm -rf tmp-*
killall -q stress > /dev/null 2>&1
killall -q glxgears > /dev/null 2>&1
killall -q fio > /dev/null 2>&1