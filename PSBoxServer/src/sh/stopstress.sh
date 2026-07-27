#!/bin/bash
pkill -9 stress > /dev/null 2>&1
pkill -9 stress-ng > /dev/null 2>&1
pkill -9 glxgears > /dev/null 2>&1
pkill -9 memtester > /dev/null 2>&1
killall -q fio > /dev/null 2>&1
killall -q ascend-dmi > /dev/null 2>&1
killall -q alan-dmi > /dev/null 2>&1