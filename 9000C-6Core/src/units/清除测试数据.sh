#!/bin/bash

pkill zenity
#rm -rf SN
#rm -rf SNINFO
rm -rf flag/AutoRun
rm -rf flag/*
touch flag/AutoRun
rm -rf /run/pass/*
rm -rf pass/*
pkill python3
