#!/bin/bash
stress -c `cat /proc/cpuinfo|grep 'processor'|wc -l|xargs echo -n` &