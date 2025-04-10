#-*-coding:utf8-*-
import os
import sys
import time
import configparser




IniConf = configparser.ConfigParser()
IniPath=os.path.join(os.path.split(os.path.realpath(__file__))[0],"config.ini")

class Config():
    def __init__(self):
        IniConf.read(IniPath)

    def Write(section,option,value):
        try:
            IniConf.read(IniPath)
            IniConf.add_section(section)
        except configparser.DuplicateSectionError:
            IniConf[section][option]=value
            IniConf.write(open(IniPath,"w"))
    def Read(section,option):
        try:
            IniConf.read(IniPath)
            return IniConf.get(section,option)
        except:
            return None
    



def DatetimeNowStr(format='%Y-%m-%d %H:%M:%S'):
    return str(time.strftime(format,time.localtime(time.time())))

