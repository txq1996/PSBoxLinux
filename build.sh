#!/bin/bash
cd PSBoxLinux
zip -r ../PSBoxLinux.zip *
cd ..
zip -r PSBoxLinux_Build_$(date +"%Y%m%d%H%M%S").zip PSBoxLinux.zip install.sh
rm PSBoxLinux.zip
