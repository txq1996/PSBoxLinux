# -*-coding:utf-8-*-
import datetime
import threading
import tkinter
import tkinter.messagebox
import tkinter.font
import os
import time
import subprocess
import configparser
import psutil

DefFont = ("NotoSans", 11)
IniConf = configparser.ConfigParser()
IniPath=os.path.join(os.path.split(os.path.realpath(__file__))[0],"config.ini")

class Utils():
    def __init__(self):
        IniConf.read(IniPath)
        
    def DatetimeNowStr(format='%Y-%m-%d %H:%M:%S'):
        return str(time.strftime(format,time.localtime(time.time())))

    def ConfigWrite(section,option,value):
        try:
            IniConf.read(IniPath)
            IniConf.add_section(section)
        except configparser.DuplicateSectionError:
            IniConf[section][option]=value
            IniConf.write(open(IniPath,"w"))
    def ConfigRead(section,option):
        try:
            IniConf.read(IniPath)
            return IniConf.get(section,option)
        except:
            return None

class MainWindow():
    def __init__(self):
        self.PSBoxStartTime = datetime.datetime.now()
        self.CPUCoreTemp = 0
        self.MaxCPUCoreTemp = 0
        self.Debug = '0'
        self.Debug = Utils.ConfigRead("psbox", "debug")
        self.Form = tkinter.Tk()
        self.Form.resizable(False, False)
        #窗口置顶
        # self.Form.wm_attributes('-topmost',1)
        # MainWindow
        self.Form.title("Linux测试工具")
        self.Form.iconphoto(False, tkinter.PhotoImage(file="logo.png"))
        self.Form.geometry('1208x850+50+50')  # width*height+left+top
        # TxtLog
        self.TXT_LOG = tkinter.Text(self.Form)
        self.TXT_LOG.place(x=3, y=450, width=1185, height=370)
        self.TXT_LOG.tag_config('error', foreground='red')  # 设置tag即插入文字的大小,颜色等
        self.TXT_LOG.tag_config('info', foreground='black')  # 设置tag即插入文字的大小,颜色等
        self.TXT_LOG.tag_config('debug', foreground='gray')  # 设置tag即插入文字的大小,颜色等
        self.scroll = tkinter.Scrollbar()
        # 放到窗口的右侧, 填充Y竖直方向
        self.scroll.pack(side=tkinter.RIGHT)
        self.scroll.place(x=1190, y=450, height=370, width=15)
        self.scroll.config(command=self.TXT_LOG.yview)
        self.TXT_LOG.config(yscrollcommand=self.scroll.set)
        # 系统信息
        self.LAB_Title = tkinter.Label(self.Form, text="启动时间:", font=DefFont)
        self.LAB_Title.place(x=5, y=820, width=1200)

        # SN输入框
        def TXT_SN_Enter(event):
            SN=self.TXT_SN.get().strip()
            open('SN', 'w').write(SN)
            self.Log_Info(f"SN写入成功:{SN}")
            return 'break'
        tkinter.Label(self.Form, text="SN:", font=DefFont).place(x=5, y=7)
        self.TXT_SN = tkinter.Entry(self.Form, font=DefFont, bg="white")
        self.TXT_SN.place(x=40, y=5, width=300, height=32)
        self.TXT_SN.bind("<Return>", TXT_SN_Enter)
        #读取已存储的SN
        if (os.path.exists("SN")):
            sn=open('SN', 'r').read()
            self.TXT_SN.delete(0,'end')
            self.TXT_SN.insert(0,sn)
            

        #自动开始测试按钮
        self.Btn_AutuRun = tkinter.Button(self.Form, text="开始自动测试", font=DefFont, bg="white", fg="black",command=self.AutoRun)
        self.Btn_AutuRun.place(x=345, y=5, width=120, height=32)
        if os.path.exists("flag/AutoRun"):
            self.Btn_AutuRun.config(text="停止自动测试")
        else:
            self.Btn_AutuRun.config(text="开始自动测试")
            
        #手动测试项目按钮Frame
        self.Buttons = tkinter.Frame(self.Form, bg="white")
        self.Buttons.place(x=4, y=41, width=1200, height=100)
        self.Units = {}
        
        #添加测试项目按钮
        for filename in sorted(os.listdir('units')):
            if filename.endswith('.sh'):
                Name = filename[0:-3]
                self.AddTestButton(Name,'units/'+filename)
                
        #自动测试项目按钮Frame
        self.AutoButtons = tkinter.Frame(self.Form, bg="white")
        self.AutoButtons.place(x=4, y=145, width=1200, height=296)
        self.UnitsAuto = {}
        
        #添加自动测试项目按钮
        for filename in sorted(os.listdir('unitsauto')):
            if filename.endswith('.sh'):
                Name = filename[0:-3]
                self.AddAutoTestButton(Name,'unitsauto/'+filename)
                
        # 后台线程启动
        threading.Thread(target=self.SubThread,daemon=True).start()

        #自动测试线程
        threading.Thread(target=self.RunAllTestScript).start()
        #聚焦到SN输入框
        self.TXT_SN.focus_set()
        #启动主窗口
        self.Form.mainloop()

    #添加自动测试按钮
    def AutoRun(self):
        if os.path.exists("flag/AutoRun"):
            os.remove("flag/AutoRun")
            self.Btn_AutuRun.config(text="开始自动测试")
        else:
            os.mknod("flag/AutoRun")
            self.Btn_AutuRun.config(text="停止自动测试")
            open('SN', 'w').write(self.TXT_SN.get().strip())
            threading.Thread(target=self.RunAllTestScript).start()
        
    #运行所有测试项目，如果不存在AutoRun 取消
    def RunAllTestScript(self):
        if not os.path.exists("flag/AutoRun"):
            self.Btn_AutuRun.config(text="开始自动测试")
            return
        try:
            for filename in sorted(os.listdir('unitsauto')):
                if not os.path.exists("flag/AutoRun"):
                    self.Btn_AutuRun.config(text="开始自动测试")
                    return
                if filename.endswith('.sh'):
                    Name = filename[0:-3]
                    # 如果目录存在测试完成TAG，则不重新运行 /run/pass/    pass/
                    if os.path.exists('/run/pass/'+filename+'.pass') or os.path.exists('pass/'+filename+'.pass'):
                        self.UnitsAuto[Name].config(bg="green", fg='white')
                    else:
                        code = self.AutoRunTestScript(Name,'unitsauto/'+filename)
                        if(code !=0):
                            #测试项目执行失败，退出自动测试
                            self.Btn_AutuRun.config(text="开始自动测试")
                            return;
            #测试全部完成 删除FLAG 
            if os.path.exists("flag/AutoRun"):
                os.remove("flag/AutoRun")
            self.Btn_AutuRun.config(text="开始自动测试")

        except :
            self.Log_Error("测试任务执行失败,测试中止")
    
    #添加自动测试按钮
    def AddAutoTestButton(self,TestName,TestScript):
        def command_proxy(*args, **kwargs):
            if (self.Debug == '1'):
                task = threading.Thread(target=lambda: self.AutoRunTestScript(TestName, TestScript))
                task.start()
        ROW = len(self.UnitsAuto)//8
        COL = len(self.UnitsAuto)%8
        self.UnitsAuto[TestName] = tkinter.Button(self.AutoButtons, text=TestName, font=DefFont,width=15, height=1, bg="white", fg="black",command=command_proxy)
        self.UnitsAuto[TestName].grid(row=ROW,column=COL,padx=1, pady=1)
        if os.path.exists('/run/pass/'+TestName+'.sh.pass') or os.path.exists('pass/'+TestName+'.sh.pass'):
            self.UnitsAuto[TestName].config(bg="green", fg='white')

    #添加手动测试按钮
    def AddTestButton(self,TestName,TestScript):
        def command_proxy(*args, **kwargs):
            task = threading.Thread(target=lambda: self.RunTestScript(TestName, TestScript))
            task.start()
        ROW = len(self.Units)//8
        COL = len(self.Units)%8
        self.Units[TestName] = tkinter.Button(self.Buttons, text=TestName, font=DefFont,width=15, height=1, bg="white", fg="black",command=command_proxy)
        self.Units[TestName].grid(row=ROW,column=COL,padx=1, pady=1)
        if os.path.exists('/run/pass/'+TestName+'.sh.pass') or os.path.exists('pass/'+TestName+'.sh.pass'):
            self.Units[TestName].config(bg="green", fg='white')
        
    #自动运行测试项目
    def AutoRunTestScript(self, TestName, TestScript):
        self.UnitsAuto[TestName].config(state=tkinter.DISABLED,bg="yellow", fg='black')
        self.Log_Info(f"[{TestName}]:开始测试" )
        process = subprocess.Popen("bash "+TestScript, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, shell=True,encoding="utf8")
        for line in iter(process.stdout.readline, ''):
            if(len(line.strip())>0):
                self.Log_Info(f"[{TestName}]:{line.strip()}")
        process.stdout.close()
        code = process.wait()
        if code != 0:
            self.UnitsAuto[TestName].config(bg="red", fg='white')
            self.Log_Error(f"[{TestName}]:测试失败")
            self.Btn_AutuRun.config(text="开始自动测试")
            os.system(f"bash sh/onautofail.sh {TestName}.sh")
        else:
            self.UnitsAuto[TestName].config(bg="green", fg='white')
            self.Log_Info(f"[{TestName}]:测试通过")
            os.system(f"bash sh/onpass.sh {TestName}.sh")
        self.UnitsAuto[TestName].config(state=tkinter.NORMAL)
        return code
 
    #手动运行测试项目
    def RunTestScript(self, TestName, TestScript):
        self.Units[TestName].config(state=tkinter.DISABLED,bg="yellow", fg='black')
        self.Log_Info(f"[{TestName}]:开始测试" )
        process = subprocess.Popen("bash "+TestScript, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, shell=True,encoding="utf8")
        for line in iter(process.stdout.readline, ''):
            if(len(line.strip())>0):
                self.Log_Info(f"[{TestName}]:{line.strip()}")
        process.stdout.close()
        code = process.wait()
        if code != 0:
            self.Units[TestName].config(bg="red", fg='white')
            self.Log_Error(f"[{TestName}]:测试失败")
            os.system(f"bash sh/onfail.sh {TestName}.sh")
        else:
            self.Units[TestName].config(bg="green", fg='white')
            self.Log_Info(f"[{TestName}]:测试通过")
            os.system(f"bash sh/onpass.sh {TestName}.sh")
        self.Units[TestName].config(state=tkinter.NORMAL)
        return code
    
    #后台线程 温度监控
    def SubThread(self):
        self.temperr = 0
        self.MaxCPUCoreTemp = 0
        self.cpuwarntemp = int(Utils.ConfigRead("psbox", "cpuwarntemp"))
        TEXT = ''
        while (True):
            time.sleep(1)
            try:
                boottime = (datetime.datetime.now() - datetime.datetime.fromtimestamp(psutil.boot_time())).seconds
                m, s = divmod(boottime, 60)
                h, m = divmod(m, 60)
                ttt = str(h) + "h" + str(m) + "m" + str(s) + "s"
                TEXT = f"启动时间:{ttt}  CPU使用率:{str(psutil.cpu_percent())}%"
                if (self.temperr < 5):
                    code, ref = subprocess.getstatusoutput("bash sh/getcoretemp.sh")
                    if (code != 0):
                        self.Log_Error(ref)
                        raise Exception(ref) 
                    self.CPUCoreTemp = int(float(open("/tmp/psboxcpucoretemp", "r").readline().strip()))
                    if (self.MaxCPUCoreTemp < self.CPUCoreTemp):
                        self.MaxCPUCoreTemp = self.CPUCoreTemp
                    TEXT=f"{TEXT}  CPU温度:{str(self.CPUCoreTemp)}  最高温度:{str(self.MaxCPUCoreTemp)}"
                    if (self.CPUCoreTemp > self.cpuwarntemp):
                        self.LAB_Title.config(bg="red", fg='white')
                        self.Log_Error('CPU温度过高:' + str(self.CPUCoreTemp))
                        os.system(f"bash sh/ontempwarn.sh {self.CPUCoreTemp}")
                    self.temperr = 0
            except :
                self.temperr = 0
                #self.temperr=self.temperr+1
                #self.Log_Error("温度读取错误:%d/5"%self.temperr)
            if self.LAB_Title:
                self.LAB_Title.config(text=TEXT)
                open('/tmp/psboxtitle', 'w').write(TEXT)


    def Log_Error(self, logmsg):
        LogMsg = Utils.DatetimeNowStr() + "-[E]:" + str(logmsg)
        with open('Logs.log', 'a') as file: file.write(LogMsg+"\n")
        self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'error')
        self.TXT_LOG.see(tkinter.END)

    def Log_Info(self, logmsg):
        LogMsg = Utils.DatetimeNowStr() + "-[I]:" + str(logmsg)
        with open('Logs.log', 'a') as file: file.write(LogMsg+"\n")
        self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'info')
        self.TXT_LOG.see(tkinter.END)

    def Log_Debug(self, logmsg):
        if (self.Debug == '1'):
            LogMsg = Utils.DatetimeNowStr() + "-[D]:" + str(logmsg)
            with open('Logs.log', 'a') as file: file.write(LogMsg+"\n")
            self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'debug')
            self.TXT_LOG.see(tkinter.END)
            
#启动脚本
os.system("bash sh/onstartup.sh")

#主窗口
MainWindow()

#退出脚本
os.system("bash sh/onexit.sh")