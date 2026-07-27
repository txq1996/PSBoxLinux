#!/bin/bash
killall -q stress > /dev/null 2>&1
killall -q stress-ng > /dev/null 2>&1
killall -q glxgears > /dev/null 2>&1
killall -q fio > /dev/null 2>&1
killall -q memtester > /dev/null 2>&1
killall -q ascend-dmi > /dev/null 2>&1
killall -q alan-dmi > /dev/null 2>&1