# -*-coding:utf-8-*-
import datetime
import io
import tkinter
import tkinter.messagebox
import tkinter.font
import _thread
import PyUtil
import os
import time
import subprocess
import psutil
import threading
import json

class MainForm():
    def __init__(self):
        os.system("bash sh/startupcommand.sh")
        self.PSBoxStartTime = datetime.datetime.now()
        DefaultFont = "NotoSans"
        DefFont = (DefaultFont, 12)
        self.CPUCoreTemp = 0
        self.MaxCPUCoreTemp = 0
        self.Form = tkinter.Tk()
        self.Form.resizable(False, False)
        # self.Form.wm_attributes('-topmost',1)
        # MainForm
        self.Form.title("PSBox For Linux 讯飞星火 2025.12.15")
        self.Form.iconphoto(False, tkinter.PhotoImage(file="logo.png"))

        screen_width = self.Form.winfo_screenwidth()
        screen_height = self.Form.winfo_screenheight()
        self.Form.geometry('1208x850') 
        self.Form.geometry("+%d+%d" % (int((screen_width - 1208)/2), int((screen_height - 850)/2)))

        #self.Form.geometry('1208x850+50+50')  # width*height+left+top
        # self.Form.config(bg="skyblue")
        # TxtLog
        self.TXT_LOG = tkinter.Text(self.Form, font=(DefaultFont, 10), bg="white")
        self.TXT_LOG.place(x=3, y=250, width=1185, height=570)
        self.TXT_LOG.tag_config('error', foreground='red')  # 设置tag即插入文字的大小,颜色等
        self.TXT_LOG.tag_config('info', foreground='black')  # 设置tag即插入文字的大小,颜色等
        self.TXT_LOG.tag_config('debug', foreground='gray')  # 设置tag即插入文字的大小,颜色等
        self.scroll = tkinter.Scrollbar()
        # 放到窗口的右侧, 填充Y竖直方向
        self.scroll.pack(side=tkinter.RIGHT)
        self.scroll.place(x=1190, y=250, height=570, width=15)
        self.scroll.config(command=self.TXT_LOG.yview)
        self.TXT_LOG.config(yscrollcommand=self.scroll.set)
        # 系统信息
        self.LAB_Title = tkinter.Label(self.Form, text="启动时间:", font=DefFont)
        self.LAB_Title.place(x=5, y=820, width=1200)

        #测试员输入框
        def TXT_User_Enter(event):
            open('Tester', 'w').write(self.TXT_User.get().strip())
            self.TXT_SN.focus_set()
            return 'break'
        tkinter.Label(self.Form, text="测试员:", font=DefFont).place(x=15, y=11)
        self.TXT_User = tkinter.Entry(self.Form, font=DefFont, bg="white")
        self.TXT_User.place(x=80, y=7, width=120, height=32)
        self.TXT_User.bind("<Return>", TXT_User_Enter)
        #读取已存储的测试员信息
        if (os.path.exists("Tester")):
            self.TXT_User.delete(0,'end')
            self.TXT_User.insert(0,open('Tester', 'r').read())

        #SN输入框
        def TXT_SN_Enter(event):
            open('Tester', 'w').write(self.TXT_User.get().strip())
            open('SN', 'w').write(self.TXT_SN.get().strip())
            self.RunTestScript("BIOS测试",self.BTN_CheckBiosVer,"sh/checkbiosver.sh")
            return 'break'
        tkinter.Label(self.Form, text="SN:", font=DefFont).place(x=215, y=11)
        self.TXT_SN = tkinter.Entry(self.Form, font=DefFont, bg="white")
        self.TXT_SN.place(x=255, y=7, width=300, height=32)
        self.TXT_SN.bind("<Return>", TXT_SN_Enter)
        #读取已存储的SN
        if (os.path.exists("SN")):
            self.TXT_SN.delete(0,'end')
            self.TXT_SN.insert(0,open('SN', 'r').read())

        self.CheckSuccess={};
        # 配置核对
        self.BTN_pzhd = tkinter.Button(self.Form, text="生成首件", font=DefFont, bg="whitesmoke", command=self.CreateFirst)
        self.BTN_pzhd.place(x=10, y=50, width=140, height=60)

        # TYPEC检测
        self.BTN_TYPECTEST = tkinter.Button(self.Form, text="TYPEC检测", font=DefFont, bg="whitesmoke")
        self.BTN_TYPECTEST.config(command=lambda: self.RunTestScript("TYPEC检测",self.BTN_TYPECTEST,"sh/testwriteusb.sh"))
        self.BTN_TYPECTEST.place(x=160, y=50, width=140, height=60)
        self.CheckSuccess[self.BTN_TYPECTEST.cget('text')]=self.BTN_TYPECTEST

        # 硬盘压力
        self.BTN_DISK_FIO = tkinter.Button(self.Form, text="硬盘压力", font=DefFont, bg="whitesmoke")
        self.BTN_DISK_FIO.config(command=lambda: self.RunTestScript("硬盘压力",self.BTN_DISK_FIO,"sh/fiotest.sh"))
        self.BTN_DISK_FIO.place(x=310, y=50, width=140, height=60)
        self.CheckSuccess[self.BTN_DISK_FIO.cget('text')]=self.BTN_DISK_FIO

        # USB检测
        #self.BTN_USB = tkinter.Button(self.Form, text="USB检测", font=DefFont, bg="whitesmoke")
        #self.BTN_USB.config(command=lambda: self.RunTestScript("USB检测",self.BTN_USB,"sh/checkusb.sh"))
        #self.BTN_USB.place(x=160, y=50, width=140, height=60)
        
        # 网口检测
        #self.BTN_Net = tkinter.Button(self.Form, text="网络检测", font=DefFont, bg="whitesmoke")
        #self.BTN_Net.config(command=lambda: self.RunTestScript("网络检测",self.BTN_Net,"sh/mestest.sh"))
        #self.BTN_Net.place(x=310, y=50, width=140, height=60)

        # 系统激活
        self.BTN_OSActive = tkinter.Button(self.Form, text="系统激活", font=DefFont, bg="whitesmoke")
        self.BTN_OSActive.config(command=lambda: self.RunTestScript("激活检测",self.BTN_OSActive,"sh/checkactive.sh"))
        self.BTN_OSActive.place(x=460, y=50, width=140, height=60)

        # 稳定性测试
        self.BTN_Stress = tkinter.Button(self.Form, text="稳定性测试", font=DefFont, bg="whitesmoke",command=self.StressTest)
        self.BTN_Stress.place(x=610, y=50, width=140, height=60)

        # CPU温度
        self.Btn_CPUTemp = tkinter.Button(self.Form, text="CPU温度", font=DefFont, bg="green", fg="white",command=self.BtnCPUTempPress)
        self.Btn_CPUTemp.place(x=760, y=50, width=140, height=60)
        self.CheckSuccess[self.Btn_CPUTemp.cget('text')]=self.Btn_CPUTemp


        # 重启测试
        self.BTN_REBOOT_TEST = tkinter.Button(self.Form, text="重启测试", font=DefFont, bg="whitesmoke")
        self.BTN_REBOOT_TEST.config(command=lambda: self.RunTestScript("重启测试",self.BTN_REBOOT_TEST,"sh/testreboot.sh force"))
        self.BTN_REBOOT_TEST.place(x=910, y=50, width=140, height=60)
        self.CheckSuccess[self.BTN_REBOOT_TEST.cget('text')]=self.BTN_REBOOT_TEST
        
        
        # 上传测试日志
        self.BTN_UploadTestLog = tkinter.Button(self.Form, text="上传测试日志", font=DefFont, bg="whitesmoke")
        self.BTN_UploadTestLog.config(command=self.UploadTestLog)
        self.BTN_UploadTestLog.place(x=1060, y=50, width=140, height=60)

        # 声音环回测试
        self.BtnAudioTest = tkinter.Button(self.Form, text="后置音频\n环回测试", font=DefFont, bg="whitesmoke")
        self.BtnAudioTest.config(command=lambda: self.RunTestScript("后置音频环回测试",self.BtnAudioTest,"AudioTest.sh 后置音频环回测试"))
        self.BtnAudioTest.place(x=10, y=115, width=140, height=60)
        self.CheckSuccess[self.BtnAudioTest.cget('text')]=self.BtnAudioTest

        # 声音环回测试2
        self.BtnAudioTest2 = tkinter.Button(self.Form, text="前置音频\n环回测试", font=DefFont, bg="whitesmoke")
        self.BtnAudioTest2.config(command=lambda: self.RunTestScript("前置音频环回测试",self.BtnAudioTest2,"AudioTest.sh 前置音频环回测试"))
        self.BtnAudioTest2.place(x=160, y=115, width=140, height=60)
        self.CheckSuccess[self.BtnAudioTest2.cget('text')]=self.BtnAudioTest2

        # 声音环回测试3
        self.BtnAudioTest3 = tkinter.Button(self.Form, text="线性输出\n环回测试", font=DefFont, bg="whitesmoke")
        self.BtnAudioTest3.config(command=lambda: self.RunTestScript("线性输出环回测试",self.BtnAudioTest3,"AudioTest.sh 线性输出环回测试"))
        self.BtnAudioTest3.place(x=310, y=115, width=140, height=60)
        self.CheckSuccess[self.BtnAudioTest3.cget('text')]=self.BtnAudioTest3

        # 摄像头测试
        #self.BtnCameraTest = tkinter.Button(self.Form, text="摄像头测试", font=DefFont, bg="whitesmoke")
        #self.BtnCameraTest.config(command=lambda: self.RunTestScript("摄像头测试",self.BtnCameraTest," -c 'python3 cameratest.py'"))
        #self.BtnCameraTest.place(x=460, y=115, width=140, height=60)

        # Smart
        self.BTN_diskinifo = tkinter.Button(self.Form, text="Smart测试", font=DefFont, bg="whitesmoke")
        self.BTN_diskinifo.config(command=lambda: self.RunTestScript("Smart测试",self.BTN_diskinifo,"sh/checksmart.sh"))
        self.BTN_diskinifo.place(x=610, y=115, width=140, height=60)
        self.CheckSuccess[self.BTN_diskinifo.cget('text')]=self.BTN_diskinifo
        
        # BIOS
        self.BTN_CheckBiosVer = tkinter.Button(self.Form, text="BIOS核对", font=DefFont, bg="whitesmoke")
        self.BTN_CheckBiosVer.config(command=lambda: self.RunTestScript("BIOS测试",self.BTN_CheckBiosVer,"sh/checkbiosver.sh"))
        self.BTN_CheckBiosVer.place(x=760, y=115, width=140, height=60)
        self.CheckSuccess[self.BTN_CheckBiosVer.cget('text')]=self.BTN_CheckBiosVer
        
        # 清除测试软件
        self.BTN_Clear = tkinter.Button(self.Form, text="清除测试软件", font=DefFont, bg="whitesmoke",command=lambda:os.system("bash sh/clear.sh"))
        self.BTN_Clear.place(x=910, y=115, width=140, height=60)

        # 清除并关机
        self.BTN_ClearAndShutdown = tkinter.Button(self.Form, text="清除并关机", font=DefFont, bg="whitesmoke",command=lambda:os.system("bash sh/clearandshutdown.sh"))
        self.BTN_ClearAndShutdown.place(x=1060, y=115, width=140, height=60)

        # DVD-RW测试
        self.BTN_DVRRW = tkinter.Button(self.Form, text="DVD-RW测试", font=DefFont, bg="whitesmoke")
        self.BTN_DVRRW.config(command=lambda: self.RunTestScript("DVD-RW测试",self.BTN_DVRRW,"sh/dvdrwtest2.sh"))
        self.BTN_DVRRW.place(x=10, y=180, width=140, height=60)
        self.CheckSuccess[self.BTN_DVRRW.cget('text')]=self.BTN_DVRRW

        # 网卡数据传输测试
        self.BTN_Iperf3Test = tkinter.Button(self.Form, text="网卡数据传输测试1", font=DefFont, bg="whitesmoke")
        self.BTN_Iperf3Test.config(command=lambda: self.RunTestScript("网卡数据传输检测1",self.BTN_Iperf3Test,"sh/testdownload.sh"))
        self.BTN_Iperf3Test.place(x=160, y=180, width=140, height=60)
        self.CheckSuccess[self.BTN_Iperf3Test.cget('text')]=self.BTN_Iperf3Test

        # 获取主机SN
        self.BTN_GetMESSN = tkinter.Button(self.Form, text="获取主机SN", font=DefFont, bg="whitesmoke")
        self.BTN_GetMESSN.config(command=self.GetMESSN)
        self.BTN_GetMESSN.place(x=310, y=180, width=140, height=60)

        # 串口测试
        self.BTN_SenialTest = tkinter.Button(self.Form, text="串口测试", font=DefFont, bg="whitesmoke")
        self.BTN_SenialTest.config(command=lambda: self.RunTestScript("串口测试",self.BTN_SenialTest,"sh/testserial.sh"))
        self.BTN_SenialTest.place(x=460, y=180, width=140, height=60)
        self.CheckSuccess[self.BTN_SenialTest.cget('text')]=self.BTN_SenialTest

        # 网卡数据传输测试2
        code, ref = subprocess.getstatusoutput("dmidecode -s baseboard-product-name | grep 'XC-LS3A6M'")
        if(code == 0):
            self.BTN_Iperf3Test2 = tkinter.Button(self.Form, text="网卡数据传输测试2", font=DefFont, bg="whitesmoke")
            self.BTN_Iperf3Test2.config(command=lambda: self.RunTestScript("网卡数据传输检测2",self.BTN_Iperf3Test2,"sh/testdownload.sh"))
            self.BTN_Iperf3Test2.place(x=610, y=180, width=140, height=60)
            self.CheckSuccess[self.BTN_Iperf3Test2.cget('text')]=self.BTN_Iperf3Test2

        # 写入SSN
        #self.BTN_WriteSSN = tkinter.Button(self.Form, text="写入SSN", font=DefFont, bg="whitesmoke")
        #self.BTN_WriteSSN.config(command=lambda: self.RunTestScript("写入SSN",self.BTN_WriteSSN,"sh/writessn.sh"))
        #self.BTN_WriteSSN.place(x=760, y=180, width=140, height=60)

        # 清除测试状态
        self.BtnClearTestState = tkinter.Button(self.Form, text="清除测试状态", font=DefFont, bg="whitesmoke")
        self.BtnClearTestState.config(command=lambda: os.system("bash sh/clearteststate.sh"))
        self.BtnClearTestState.place(x=910, y=180, width=140, height=60)


        # 后台线程启动
        _thread.start_new_thread(self.SubTestThread, ())

        # 温度监控线程启动
        _thread.start_new_thread(self.SubThread, ())
        _thread.start_new_thread(self.StressCheck, ())

        self.TXT_User.focus_set()

        # 加载保存的颜色
        try:
            self.LoadTestState() 
        except:
            self.Log_Error("加载测试状态失败")

        self.Form.mainloop()
        os.system("bash sh/exitcommand.sh")
        exit(0)

    def SubTestThread(self):
        # 自动开始测试
        #self.RunTestScriptExt("网络检测",self.BTN_Net,"sh/mestest.sh")
        self.AutoRunTestScriptWithFlag("重启测试",self.BTN_REBOOT_TEST,"sh/testreboot.sh")
        self.RunTestScriptExt("Smart测试",self.BTN_diskinifo,"sh/checksmart.sh")
        self.RunTestScriptExt("激活检测",self.BTN_OSActive,"sh/checkactive.sh")
        if (os.path.exists("First.info")):
            self.BTN_pzhd.config(text="配置核对", command=self.CheckInfo)
            self.CheckInfo()
            self.StressTest()
            self.TXT_User.focus_set()

    def SubThread(self):
        self.temperr = 0
        self.MaxCPUCoreTemp = 0
        self.cpuwarntemp = int(PyUtil.Config.Read("psbox", "cpuwarntemp"))
        self.Log_Info("开始温度监控")
        HistoryBurnInTime = 0
        for filename in os.listdir('TestLog/BurnInLog'):
            filepath = os.path.join('TestLog/BurnInLog', filename)
            if os.path.isdir(filepath):
                continue
            HistoryBurnInTime += int(open(filepath, 'r').read())

        while (True):
            time.sleep(1)
            try:
                boottime = (datetime.datetime.now() - datetime.datetime.fromtimestamp(psutil.boot_time())).seconds
                boottime_m, bootime_s = divmod(boottime, 60)
                boottime_h, boottime_m = divmod(boottime_m, 60)
                boottime_text = str(boottime_h) + "h" + str(boottime_m) + "m" + str(bootime_s) + "s"
                TEXT = "启动时间:" + boottime_text + "  CPU使用率:" + str(psutil.cpu_percent()) + "%"
                if(HistoryBurnInTime != 0):
                    TotalBurnInTime=boottime+HistoryBurnInTime
                    TotalBurnInTime_m, TotalBurnInTime_s = divmod(TotalBurnInTime, 60)
                    TotalBurnInTime_h, TotalBurnInTime_m = divmod(TotalBurnInTime_m, 60)
                    TotalBurnInTime_text = str(TotalBurnInTime_h) + "h" + str(TotalBurnInTime_m) + "m" + str(TotalBurnInTime_s) + "s"
                    TEXT = "启动时间:" + boottime_text +"  累计运行时间:" + TotalBurnInTime_text +"  CPU使用率:" + str(psutil.cpu_percent()) + "%"
                self.LAB_Title.config(text=TEXT)
                if (self.temperr < 5):
                    code, ref = subprocess.getstatusoutput("bash sh/getcoretemp.sh")
                    if (code != 0):
                        self.Log_Error(ref)
                        raise Exception(ref) 
                    self.CPUCoreTemp = int(float(open("/tmp/psboxcpucoretemp", "r").readline().strip()))
                    if (self.MaxCPUCoreTemp < self.CPUCoreTemp):
                        self.MaxCPUCoreTemp = self.CPUCoreTemp
                    self.Btn_CPUTemp.config(text="CPU温度:" + str(self.CPUCoreTemp) + "\n最高温度:" + str(self.MaxCPUCoreTemp))
                    if (self.CPUCoreTemp > self.cpuwarntemp):
                        self.Btn_CPUTemp.config(bg="red", fg='white')
                        self.Log_Error('CPU温度过高:' + str(self.CPUCoreTemp))
                    self.temperr = 0
                if (self.temperr == 5):
                    self.temperr+=1
                    self.Log_Info("温度读取错误连续超过5次，关闭温度检测")
            except :
                self.temperr=self.temperr+1
            self.SaveTestState()

    # 重置温度按钮
    def BtnCPUTempPress(self):
        self.Log_Error("重置温度检测数据")
        self.Btn_CPUTemp.config(bg="green", fg='white')
        self.temperr = 0
        self.MaxCPUCoreTemp = 0



    def GetMESSN(self):
        def async_task():
            code =self.RunTestScriptExt("获取主机SN",self.BTN_GetMESSN,"sh/getmessn.sh");
            if (code == 0):
                self.TXT_SN.delete(0,'end');
                self.TXT_SN.insert(0,open('SN', 'r').read())
                self.RunTestScriptExt("BIOS测试",self.BTN_CheckBiosVer,"sh/checkbiosver.sh")
        threading.Thread(target=async_task, daemon=True).start()

    # 配置检测
    def CheckInfo(self):
        code, info = subprocess.getstatusoutput("bash sh/sysinfo.sh")
        if (code == 0):
            open('Current.info', 'w').write(info)
            code, ref = subprocess.getstatusoutput("diff First.info Current.info -U 0")
            if (code == 0):
                self.Log_Info("配置核对成功\n"+info)
                self.BTN_pzhd.config(bg="green", fg='white')
            else:
                self.Log_Error("配置核对失败。请检查异常\n" + ref.replace("First.info","首件信息").replace("Current.info","当前信息"))
                self.BTN_pzhd.config(bg="red", fg='white')
        else:
            self.Log_Error("配置核对失败。请检查异常\n" + info)
            self.BTN_pzhd.config(bg="red", fg='white')
        return


    # 制作首件
    def CreateFirst(self):
        code, ref = subprocess.getstatusoutput("bash sh/sysinfo.sh")
        if (code == 0):
            self.Log_Info("首件信息创建完成\n" + ref);
            open('First.info', 'w').write(ref)
            self.BTN_pzhd.config(bg="green", fg='white')
        else:
            self.Log_Error("首件信息创建失败。请检查异常\n" + ref)
            self.BTN_pzhd.config(bg="red", fg='white')
        return


    # 稳定性测试
    def StressTest(self):
        if (self.BTN_Stress.cget("text") == "稳定性测试"):
            os.system("sh sh/startstress.sh")
            self.BTN_Stress.config(text="稳定性测试\n运行中...")
            self.Log_Info("开始稳定性测试")
            self.BTN_Stress.config(bg="green", fg='white')
        else:
            os.system("sh sh/stopstress.sh")
            self.BTN_Stress.config(text="稳定性测试")
            self.Log_Error("停止稳定性测试")
            self.BTN_Stress.config(bg="red", fg='white')

    def StressCheck(self):
        while (True):
            time.sleep(2)
            if (self.BTN_Stress.cget("text")=="稳定性测试\n运行中..."):
                code, ref = subprocess.getstatusoutput("bash sh/checkstress.sh")
                if (code == 0):
                    self.BTN_UploadTestLog.config(state=tkinter.NORMAL)
                else:
                    self.BTN_Stress.config(text="稳定性测试")
                    self.Log_Error("稳定性测试异常停止\n"+ref)
                    self.BTN_Stress.config(bg="red", fg='white')
                    self.BTN_UploadTestLog.config(state=tkinter.DISABLED)

                

            
    def Log_Error(self, logmsg):
        LogMsg = PyUtil.DatetimeNowStr() + "-[ERROR]:" + str(logmsg)
        with open('TestLog/Logs.log', 'a') as file: file.write(LogMsg+"\n")
        self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'error')
        self.TXT_LOG.see("end")

    def Log_Info(self, logmsg):
        LogMsg = PyUtil.DatetimeNowStr() + "-[INFO]:" + str(logmsg)
        with open('TestLog/Logs.log', 'a') as file: file.write(LogMsg+"\n")
        self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'info')
        self.TXT_LOG.see("end")

    def Log_Debug(self, logmsg):
        if (PyUtil.Config.Read("psbox", "debug") == '1'):
            LogMsg = PyUtil.DatetimeNowStr() + "-[DEBUG]:" + str(logmsg)
            with open('TestLog/Logs.log', 'a') as file: file.write(LogMsg+"\n")
            self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'debug')
            self.TXT_LOG.see("end")

    def RunTestScript(self,TestName,TestButton, TestScript):
            task = threading.Thread(daemon=True,target=lambda: self.RunTestScriptExt(TestName,TestButton,TestScript))
            task.start()

    #手动运行测试项目
    def RunTestScriptExt(self,TestName,TestButton, TestScript):
        open('Tester', 'w').write(self.TXT_User.get().strip())
        open('SN', 'w').write(self.TXT_SN.get().strip())
        self.Log_Info(TestName+":开始")
        TestButton.config(bg="yellow", fg='black',state=tkinter.DISABLED)
        process = subprocess.Popen("bash "+TestScript, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, shell=True,encoding="utf8")
        try:
            for line in iter(process.stdout.readline, ''):
                if(len(line.strip())>0):
                    self.Log_Info(f"{line.strip()}")
                    time.sleep(0.005)
            process.stdout.close()
            code = process.wait()
            if (code == 0):
                self.Log_Info(TestName+"成功")
                TestButton.config(bg="green", fg='white',state=tkinter.NORMAL)
            else:
                self.Log_Error(TestName+"失败")
                TestButton.config(bg="red", fg='white',state=tkinter.NORMAL)
            return code
        except Exception as e:
            self.Log_Error(e)
            TestButton.config(bg="red", fg='white',state=tkinter.NORMAL)
            return -1


    # 保存测试状态
    def SaveTestState(self):
        colors = {}
        def traverse(widgets):
            for widget in widgets:
                if widget.winfo_class() == 'Button':
                    name = widget.winfo_name()
                    if name:
                        color = widget.cget('bg')
                        fg_color = widget.cget('fg')
                        colors[name] = {'bg': color, 'fg': fg_color}
                traverse(widget.winfo_children())
        traverse(self.Form.winfo_children())
        with open('TestState.json', 'w') as f:
            json.dump(colors, f)

    # 加载测试状态
    def LoadTestState(self):
        if not os.path.exists('TestState.json'):
            return
        with open('TestState.json', 'r') as f:
            colors = json.load(f)
        def traverse(widgets):
            for widget in widgets:
                if widget.winfo_class() == 'Button':
                    name = widget.winfo_name()
                    if name in colors:
                        widget.config(
                        bg=colors[name]['bg'],
                        fg=colors[name]['fg']
                        )
                traverse(widget.winfo_children())
        traverse(self.Form.winfo_children())

    # 窗口关闭事件
    def FormExit(self):
        self.SaveTestState()
        self.Form.destroy()

    # 上传测试记录
    def UploadTestLog(self):
        for btn in self.CheckSuccess:
            if(self.CheckSuccess[btn].cget('bg') != 'green'):
                self.Log_Error("存在未通过测试项，无法上传测试日志:"+btn)
                return
        self.RunTestScript("上传测试日志",self.BTN_UploadTestLog,"sh/uploadlog.sh")
    
    # 带标志自动运行测试项目
    def AutoRunTestScriptWithFlag(self,TestName,TestButton, TestScript):
        if os.path.exists(TestScript+'.autorun'):
            self.RunTestScriptExt(TestName,TestButton,TestScript)    
            
MainForm()