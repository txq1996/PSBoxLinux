#-*-coding:utf8-*-
import os
import sys
import time
import configparser
import pyaudio
import wave
import contextlib
import webbrowser
import difflib
import subprocess
import pwd

username=pwd.getpwuid(os.getuid()).pw_name
strings_to_remove = ['验证成功','请输入密码:','请输入密码：','请输入密码','输入密码:','输入密码：','输入密码',"[sudo] "+username+" 的密码：","[sudo] "+username+" 的密码:"]

def ExecCommand(command):
    code,ref = subprocess.getstatusoutput(command)
    for string in strings_to_remove:
        ref = ref.replace(string, '')
    return code,ref.strip()


def ExecSh(ShFile):
    id = "/tmp/pyutil-" + str(uuid.uuid1())
    code,ref = subprocess.getstatusoutput("bash " + ShFile + ">" + id)
    res=open(id,'r').read()
    os.remove(id)
    return code,res.strip()


def CheckDiff(text1,text2):
    d = difflib.HtmlDiff()
    htmlContent = d.make_file(text1,text2)
    with open('diff.html','w') as f:
        f.write(htmlContent)
        #webbrowser.open('diff.html')
        os.system("echo y|sudo su `who | awk '{print $1}'` xdg-open diff.html &")

        #os.system("sudo su `users | head -n 1` xdg-open diff.html")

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


def GetRootPermi():
    passwd=IniConf.get("System","Password")
    exitcode= os.system('echo '+passwd+'| sudo -S echo try login')
    if(exitcode!=0):
        print(DatetimeNowStr()+':root login fail, please check Pasword in Config Path')
        sys.exit(1)
    else:
        print(DatetimeNowStr()+':root login success')








def AudioPlay(file):
    chunk = 1024  
    wf = wave.open(file, 'rb')
    p = pyaudio.PyAudio()
    stream = p.open(format=p.get_format_from_width(wf.getsampwidth()), channels=wf.getnchannels(),rate=wf.getframerate(), output=True)
    data = wf.readframes(chunk)  # 读取数据

    while data != b'':  # 播放
        stream.write(data)
        data = wf.readframes(chunk)
    stream.stop_stream()  # 停止数据流
    stream.close()
    p.terminate()  # 关闭 PyAudio




CHUNK = 1024
FORMAT = pyaudio.paInt16
CHANNELS = 2
RATE = 44100
RECORD_SECONDS = 5
def AudioRecord(filename='record.wav',record_seconds=5):
    p = pyaudio.PyAudio()
    stream = p.open(format=FORMAT,
                    channels=CHANNELS,
                    rate=RATE,
                    input=True,
                    frames_per_buffer=CHUNK)
    print("* recording")
    frames = []
    for i in range(0, int(RATE / CHUNK * record_seconds)):
        data = stream.read(CHUNK)
        frames.append(data)
    print("* done recording")
    stream.stop_stream()
    stream.close()
    p.terminate()
    wf = wave.open(filename, 'wb')
    wf.setnchannels(CHANNELS)
    wf.setsampwidth(p.get_sample_size(FORMAT))
    wf.setframerate(RATE)
    wf.writeframes(b''.join(frames))
    wf.close()
