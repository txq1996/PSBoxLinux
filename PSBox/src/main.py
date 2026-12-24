# -*-coding:utf-8-*-
import datetime
import tkinter
import tkinter.messagebox
import _thread
import os
import time
import subprocess
import psutil
import threading
import json
import re
import sys
import configparser



# 摄像头测试窗口，返回0通过/1失败
def ShowCameraTest(imageFile="/tmp/00000001.png"):

    result = {"code": 1}

    def onRetry():
        capture()

    def onPass():
        result["code"] = 0
        window.destroy()

    def onFail():
        result["code"] = 1
        window.destroy()

    def callback():
        return


    window = tkinter.Tk()

    window.title("PSBox For Linux 摄像头测试")
    window.resizable(False, False)
    window.geometry("1208x850+50+50")

    # 禁止关闭
    window.protocol("WM_DELETE_WINDOW", callback)


    # 保存PhotoImage引用，防止被回收
    imageRef = {"photo": None}


    imageLabel = tkinter.Label(window)
    imageLabel.place(x=0, y=0)


    def capture():

        code, ref = subprocess.getstatusoutput(
            "cd /tmp/ && mplayer -vo png -frames 1 tv://"
        )

        if code != 0:
            print(ref)
            return


        if not os.path.exists(imageFile):
            print("拍照失败")
            return


        try:
            photo = tkinter.PhotoImage(file=imageFile)

            imageRef["photo"] = photo

            imageLabel.configure(
                image=photo
            )

        except Exception as e:
            print("图片加载失败:", e)



    tkinter.Button(
        window,
        text="重试",
        bg="whitesmoke",
        command=onRetry
    ).place(
        x=400,
        y=800,
        width=100,
        height=40
    )


    tkinter.Button(
        window,
        text="通过",
        bg="whitesmoke",
        command=onPass
    ).place(
        x=550,
        y=800,
        width=100,
        height=40
    )


    tkinter.Button(
        window,
        text="失败",
        bg="whitesmoke",
        command=onFail
    ).place(
        x=700,
        y=800,
        width=100,
        height=40
    )

    capture()
    window.mainloop()
    return result["code"]



# 音频环回测试窗口，返回0通过/-1失败
def ShowAudioTest(sampleImage="sample.png",resultImage="TestLog/AudioTest.png"):

    result = {"code": -1}

    def onPass():
        result["code"] = 0
        window.destroy()

    def onFail():
        result["code"] = -1
        window.destroy()


    FontName = "NotoSans"
    DefaultFont = (FontName, 15)

    window = tkinter.Tk()
    window.wm_attributes('-topmost', 1)
    window.geometry("700x414")
    window.overrideredirect(True)

    screenWidth = window.winfo_screenwidth()
    screenHeight = window.winfo_screenheight()

    window.geometry("+%d+%d" %
                    (int((screenWidth - 640) / 2),
                     int((screenHeight - 414) / 2)))


    # 保存图片引用，防止被GC回收
    images = []


    upperFrame = tkinter.Frame(window)
    upperFrame.pack(
        side=tkinter.TOP,
        fill=tkinter.BOTH,
        expand=True
    )

    lowerFrame = tkinter.Frame(window)
    lowerFrame.pack(
        side=tkinter.BOTTOM,
        fill=tkinter.BOTH,
        expand=True
    )


    frame1 = tkinter.Frame(upperFrame)
    frame1.pack(
        side=tkinter.TOP,
        padx=5,
        pady=5
    )

    tkinter.Label(
        frame1,
        text="音频样本",
        font=DefaultFont
    ).pack()


    # 直接使用tkinter读取PNG
    photo1 = tkinter.PhotoImage(file=sampleImage)
    images.append(photo1)

    tkinter.Label(
        frame1,
        image=photo1
    ).pack()



    frame2 = tkinter.Frame(upperFrame)
    frame2.pack(
        side=tkinter.TOP,
        padx=5,
        pady=5
    )

    tkinter.Label(
        frame2,
        text="测试结果",
        font=DefaultFont
    ).pack()


    photo2 = tkinter.PhotoImage(file=resultImage)
    images.append(photo2)

    tkinter.Label(
        frame2,
        image=photo2
    ).pack()



    tkinter.Button(
        lowerFrame,
        text="测试通过",
        width=15,
        height=3,
        font=DefaultFont,
        bg="whitesmoke",
        command=onPass
    ).pack(
        side=tkinter.LEFT,
        expand=True
    )


    tkinter.Button(
        lowerFrame,
        text="测试失败",
        width=15,
        height=3,
        font=DefaultFont,
        bg="whitesmoke",
        command=onFail
    ).pack(
        side=tkinter.RIGHT,
        expand=True
    )


    window.mainloop()

    return result["code"]


if len(sys.argv) > 1:
    name = sys.argv[1]

    if name == "AudioTest":
        resultImage = "TestLog/AudioTest" + sys.argv[2] + ".png"
        result = ShowAudioTest(sampleImage="sample.png",resultImage=resultImage)
        sys.exit(result)

    if name == "CameraTest":
        result = ShowCameraTest()
        sys.exit(result)

iniConf = configparser.ConfigParser()


if getattr(sys, 'frozen', False):
    basePath = os.path.dirname(sys.executable)
else:
    basePath = os.path.dirname(os.path.realpath(__file__))

iniPath = os.path.join(basePath, "config.ini")


# 配置读取
class Config():
    def Read(section,option):
        try:
            iniConf.read(iniPath)
            return iniConf.get(section,option)
        except configparser.Error:
            return None
    



# 当前时间字符串
def DatetimeNowStr(format='%Y-%m-%d %H:%M:%S'):
    return str(time.strftime(format,time.localtime(time.time())))


# 主界面
class MainForm():
    def __init__(self):
        os.system("bash sh/startupcommand.sh")
        FontName = "NotoSans"
        DefaultFont = (FontName, 12)
        self.CPUCoreTemp = 0
        self.MaxCPUCoreTemp = 0
        self.Form = tkinter.Tk()
        self.Form.resizable(False, False)
        # self.Form.wm_attributes('-topmost',1)
        # MainForm
        self.Form.title("PSBox For Linux")
        self.Form.iconphoto(False, tkinter.PhotoImage(file="logo.png"))

        screenWidth = self.Form.winfo_screenwidth()
        screenHeight = self.Form.winfo_screenheight()
        self.Form.geometry('1208x850') 
        self.Form.geometry("+%d+%d" % (int((screenWidth - 1208)/2), int((screenHeight - 850)/2)))

        #self.Form.geometry('1208x850+50+50')  # width*height+left+top
        # self.Form.config(bg="skyblue")
        # 日志文本框
        self.TXT_LOG = tkinter.Text(self.Form, font=(FontName, 10), bg="white")
        self.TXT_LOG.place(x=3, y=250, width=1185, height=570)
        self.TXT_LOG.tag_config('error', foreground='red')
        self.TXT_LOG.tag_config('info', foreground='black')
        self.TXT_LOG.tag_config('debug', foreground='gray')
        self.scroll = tkinter.Scrollbar()
        # 放到窗口的右侧, 填充Y竖直方向
        self.scroll.pack(side=tkinter.RIGHT)
        self.scroll.place(x=1190, y=250, height=570, width=15)
        self.scroll.config(command=self.TXT_LOG.yview)
        self.TXT_LOG.config(yscrollcommand=self.scroll.set)
        # 系统信息
        self.LAB_Title = tkinter.Label(self.Form, text="启动时间:", font=DefaultFont)
        self.LAB_Title.place(x=5, y=820, width=1200)

        # 测试员输入框
        def TXT_User_Enter(event):
            open('Tester', 'w').write(self.TXT_User.get().strip())
            self.TXT_SN.focus_set()
            return 'break'
        tkinter.Label(self.Form, text="测试员:", font=DefaultFont).place(x=15, y=11)
        self.TXT_User = tkinter.Entry(self.Form, font=DefaultFont, bg="white")
        self.TXT_User.place(x=80, y=7, width=120, height=32)
        self.TXT_User.bind("<Return>", TXT_User_Enter)
        # 读取已存储的测试员信息
        if os.path.exists("Tester"):
            self.TXT_User.delete(0,'end')
            self.TXT_User.insert(0,open('Tester', 'r').read())

        # SN输入框
        def TXT_SN_Enter(event):
            self.BTN_XXDU.invoke()
            return 'break'

        tkinter.Label(self.Form, text="SN:", font=DefaultFont).place(x=215, y=11)
        self.TXT_SN = tkinter.Entry(self.Form, font=DefaultFont, bg="white")
        self.TXT_SN.place(x=255, y=7, width=300, height=32)
        self.TXT_SN.bind("<Return>", TXT_SN_Enter)
        # 读取已存储的SN
        if os.path.exists("SN"):
            self.TXT_SN.delete(0,'end')
            self.TXT_SN.insert(0,open('SN', 'r').read())

        self.CheckItems={}
        self.TestStateCache=None

        self.BTN_XXDU = tkinter.Button(self.Form, text="信息读取", font=DefaultFont, bg="whitesmoke", command=self.GetInfo)
        self.BTN_XXDU.place(x=600, y=6, width=140, height=33)

        # 老化4H自动关机
        self.BTN_Aging = tkinter.Button(self.Form, text="老化4H自动关机", font=DefaultFont, bg="whitesmoke", command=self.AgingTest)
        self.BTN_Aging.place(x=1060, y=6, width=140, height=33)

        # 配置核对
        self.BTN_CheckInfo = tkinter.Button(self.Form, text="配置核对", font=DefaultFont, bg="whitesmoke", command=lambda: self.RunTestScriptAsync("配置核对",self.BTN_CheckInfo,"sh/checkinfo.sh"))
        self.BTN_CheckInfo.place(x=10, y=50, width=140, height=60)

        # USB检测
        self.BTN_USB = tkinter.Button(self.Form, text="USB检测", font=DefaultFont, bg="whitesmoke")
        self.BTN_USB.config(command=lambda: self.RunTestScriptAsync("USB检测",self.BTN_USB,"sh/checkusb.sh"))
        self.BTN_USB.place(x=160, y=50, width=140, height=60)

        # 网口检测
        self.BTN_Net = tkinter.Button(self.Form, text="网络检测", font=DefaultFont, bg="whitesmoke")
        self.BTN_Net.config(command=lambda: self.RunTestScriptAsync("网络检测",self.BTN_Net,"sh/mestest.sh"))
        self.BTN_Net.place(x=310, y=50, width=140, height=60)

        # 系统激活
        self.BTN_OSActive = tkinter.Button(self.Form, text="系统激活", font=DefaultFont, bg="whitesmoke")
        self.BTN_OSActive.config(command=lambda: self.RunTestScriptAsync("激活检测",self.BTN_OSActive,"sh/checkactive.sh"))
        self.BTN_OSActive.place(x=460, y=50, width=140, height=60)

        # 稳定性测试
        self.BTN_Stress = tkinter.Button(self.Form, text="稳定性测试", font=DefaultFont, bg="whitesmoke",command=self.StressTest)
        self.BTN_Stress.place(x=610, y=50, width=140, height=60)

        # CPU温度
        self.BTN_CPUTemp = tkinter.Button(self.Form, text="CPU温度", font=DefaultFont, bg="green", fg="white",command=self.ResetCPUTemp)
        self.BTN_CPUTemp.place(x=760, y=50, width=140, height=60)

        # DVD测试
        self.BTN_DVDTest = tkinter.Button(self.Form, text="DVD在位测试", font=DefaultFont, bg="whitesmoke")
        self.BTN_DVDTest.config(command=lambda: self.RunTestScriptAsync("DVD在位测试",self.BTN_DVDTest,"sh/checkdvd.sh"))
        self.BTN_DVDTest.place(x=910, y=50, width=140, height=60)
        
        # 上传测试日志
        self.BTN_UploadTestLog = tkinter.Button(self.Form, text="上传测试日志", font=DefaultFont, bg="whitesmoke")
        self.BTN_UploadTestLog.config(command=self.UploadTestLog)
        self.BTN_UploadTestLog.place(x=1060, y=50, width=140, height=60)

        # 声音环回测试
        self.BTN_AudioTest = tkinter.Button(self.Form, text="后置音频\n环回测试", font=DefaultFont, bg="whitesmoke")
        self.BTN_AudioTest.config(command=lambda: self.RunTestScriptAsync("后置音频环回测试",self.BTN_AudioTest,"sh/AudioTest.sh 后置音频环回测试"))
        self.BTN_AudioTest.place(x=10, y=115, width=140, height=60)

        # 声音环回测试2
        self.BTN_AudioTest2 = tkinter.Button(self.Form, text="前置音频\n环回测试", font=DefaultFont, bg="whitesmoke")
        self.BTN_AudioTest2.config(command=lambda: self.RunTestScriptAsync("前置音频环回测试",self.BTN_AudioTest2,"sh/AudioTest.sh 前置音频环回测试"))
        self.BTN_AudioTest2.place(x=160, y=115, width=140, height=60)

        # 写入SSN
        self.BTN_SSNWrite = tkinter.Button(self.Form, text="写入SSN", font=DefaultFont, bg="whitesmoke")
        self.BTN_SSNWrite.config(command=lambda: self.RunTestScriptAsync("写入SSN",self.BTN_SSNWrite,"sh/writessn.sh"))
        self.BTN_SSNWrite.place(x=310, y=115, width=140, height=60)

        # 摄像头测试
        #self.BTN_CameraTest = tkinter.Button(self.Form, text="摄像头测试", font=DefaultFont, bg="whitesmoke")
        #self.BTN_CameraTest.config(command=lambda: self.RunTestScriptAsync("摄像头测试",self.BTN_CameraTest," -c 'python3 cameratest.py'"))
        #self.BTN_CameraTest.place(x=460, y=115, width=140, height=60)

        # 硬盘分区
        self.BTN_DiskInit = tkinter.Button(self.Form, text="硬盘分区", font=DefaultFont, bg="whitesmoke")
        self.BTN_DiskInit.config(command=lambda: self.RunTestScriptAsync("硬盘分区",self.BTN_DiskInit,"sh/initdisk.sh"))
        self.BTN_DiskInit.place(x=460, y=115, width=140, height=60)

        # Smart
        self.BTN_DiskInfo = tkinter.Button(self.Form, text="Smart测试", font=DefaultFont, bg="whitesmoke")
        self.BTN_DiskInfo.config(command=lambda: self.RunTestScriptAsync("Smart测试",self.BTN_DiskInfo,"sh/checksmart.sh"))
        self.BTN_DiskInfo.place(x=760, y=115, width=140, height=60)
        
        # BIOS
        self.BTN_CheckBiosVer = tkinter.Button(self.Form, text="BIOS核对", font=DefaultFont, bg="whitesmoke")
        self.BTN_CheckBiosVer.config(command=lambda: self.RunTestScriptAsync("BIOS测试",self.BTN_CheckBiosVer,"sh/checkbiosver.sh"))
        self.BTN_CheckBiosVer.place(x=610, y=115, width=140, height=60)
        self.CheckItems[self.BTN_CheckBiosVer.cget('text')]=self.BTN_CheckBiosVer
        
        if os.path.exists("TESTOS"):
            # 测试模式下
            self.BTN_ExitTestMode = tkinter.Button(self.Form, text="退出测试模式", font=DefaultFont, bg="whitesmoke",command=lambda: self.RunTestScriptAsync("退出测试模式",self.BTN_ExitTestMode,"sh/exittestmode.sh"))
            self.BTN_ExitTestMode.place(x=1060, y=180, width=140, height=60)
        else:
            # 清除测试软件功能已取消，x=910,y=115位置留空，防止误点清除测试软件
            # 清除测试软件
            # self.BTN_Clear = tkinter.Button(self.Form, text="清除测试软件", font=DefaultFont, bg="whitesmoke",command=lambda:os.system("bash sh/clear.sh"))
            # self.BTN_Clear.place(x=910, y=115, width=140, height=60)

            # 清除并关机
            self.BTN_ClearAndShutdown = tkinter.Button(self.Form, text="清除并关机", font=DefaultFont, bg="whitesmoke",command=lambda:os.system("bash sh/clearandshutdown.sh"))
            self.BTN_ClearAndShutdown.place(x=1060, y=115, width=140, height=60)
            

        # DVD-RW测试
        self.BTN_DVDRW = tkinter.Button(self.Form, text="DVD-RW测试", font=DefaultFont, bg="whitesmoke")
        self.BTN_DVDRW.config(command=lambda: self.RunTestScriptAsync("DVD-RW测试",self.BTN_DVDRW,"sh/dvdrwtest.sh"))
        self.BTN_DVDRW.place(x=10, y=180, width=140, height=60)

        self.BTN_Iperf3Test = tkinter.Button(self.Form, text="网卡数据传输测试1", font=DefaultFont, bg="whitesmoke")
        self.BTN_Iperf3Test.config(command=lambda: self.RunTestScriptAsync("网卡数据传输检测1",self.BTN_Iperf3Test,"sh/testdownload.sh"))
        self.BTN_Iperf3Test.place(x=160, y=180, width=140, height=60)

        # 获取主机SN
        self.BTN_GetMESSN = tkinter.Button(self.Form, text="获取主机SN", font=DefaultFont, bg="whitesmoke")
        self.BTN_GetMESSN.config(command=self.GetMESSN)
        self.BTN_GetMESSN.place(x=310, y=180, width=140, height=60)

        # 串口测试
        self.BTN_SerialTest = tkinter.Button(self.Form, text="串口测试", font=DefaultFont, bg="whitesmoke")
        self.BTN_SerialTest.config(command=lambda: self.RunTestScriptAsync("串口测试",self.BTN_SerialTest,"sh/testserial.sh"))
        self.BTN_SerialTest.place(x=460, y=180, width=140, height=60)

        # PGM9000写入DMI
        self.BTN_M900DMI = tkinter.Button(self.Form, text="PGM900写入DMI", font=DefaultFont, bg="whitesmoke")
        self.BTN_M900DMI.config(command=lambda: self.RunTestScriptAsync("PGM900写入DMI",self.BTN_M900DMI,"sh/M900DMI.sh"))
        self.BTN_M900DMI.place(x=610, y=180, width=140, height=60)

        # 配置核对2
        self.BTN_CheckInfo2 = tkinter.Button(self.Form, text="配置核对2", font=DefaultFont, bg="whitesmoke")
        self.BTN_CheckInfo2.config(command=lambda: self.RunTestScriptAsync("配置核对2",self.BTN_CheckInfo2,"sh/checkinfo2.sh"))
        self.BTN_CheckInfo2.place(x=760, y=180, width=140, height=60)
        self.CheckItems[self.BTN_CheckInfo2.cget('text')]=self.BTN_CheckInfo2

        # 清除测试状态
        self.BTN_ClearTestState = tkinter.Button(self.Form, text="清除测试状态", font=DefaultFont, bg="whitesmoke")
        self.BTN_ClearTestState.config(command=lambda: os.system("bash sh/clearteststate.sh"))
        self.BTN_ClearTestState.place(x=910, y=180, width=140, height=60)

        # 重启测试
        self.BTN_RebootTest = tkinter.Button(self.Form, text="重启测试", font=DefaultFont, bg="whitesmoke")
        self.BTN_RebootTest.config(command=lambda: self.RunTestScriptAsync("重启测试",self.BTN_RebootTest,"sh/testreboot.sh force"))
        self.BTN_RebootTest.place(x=1060, y=180, width=140, height=60)
        

        # 温度监控线程启动
        _thread.start_new_thread(self.MonitorThread, ())
        # 稳定性测试监控线程启动
        _thread.start_new_thread(self.StressCheck, ())
        # 加载保存的颜色
        try:
            self.LoadTestState() 
        except Exception:
            self.LogError("加载测试状态失败")

        self.BTN_Net.invoke()
        self.BTN_DiskInfo.invoke()
        self.BTN_OSActive.invoke()
        self.TXT_User.focus_set()
        self.BTN_Stress.invoke()
        if os.path.exists("SN"):
            self.BTN_CheckInfo.invoke()
            self.BTN_CheckInfo2.invoke()
        self.TXT_User.focus_set()
        

        # 显示上次老化测试结果，并在弹窗中再次显示相同日志内容
        if os.path.exists("AgingResult"):
            agingResult = open("AgingResult", 'r').read().strip()
            logMessage = "上次老化测试结果:" + agingResult
            if agingResult.startswith("PASS"):
                self.LogAuto(logMessage)
                showResultPopup = tkinter.messagebox.showinfo
            else:
                self.LogError(logMessage)
                showResultPopup = tkinter.messagebox.showwarning
                if agingResult.startswith("RUNNING"):
                    logMessage = "上次老化测试结果:上次老化测试异常中断(运行中断电或被强制终止)\n" + agingResult
                    self.LogError(logMessage)
            self.Form.after(200, lambda: showResultPopup("老化测试结果", logMessage, parent=self.Form))

        self.Form.mainloop()
        os.system("bash sh/exitcommand.sh")
        exit(0)


    # 监控线程: 自动运行重启测试、刷新运行时间、监控CPU温度
    def MonitorThread(self):
        # 需要重启测试项目自动运行，必须放在子线程，否则会阻塞主线程，无法显示窗口
        self.AutoRunTestScriptWithFlag("重启测试",self.BTN_RebootTest,"sh/testreboot.sh")
        self.tempErr = 0
        self.cpuWarnTemp = int(Config.Read("psbox", "cpuwarntemp"))
        self.LogAuto("开始温度监控")
        historyBurnInTime = 0
        for filename in os.listdir('TestLog/BurnInLog'):
            filepath = os.path.join('TestLog/BurnInLog', filename)
            if os.path.isdir(filepath):
                continue
            historyBurnInTime += int(open(filepath, 'r').read())

        while True:
            time.sleep(1)
            try:
                boottime = (datetime.datetime.now() - datetime.datetime.fromtimestamp(psutil.boot_time())).seconds
                boottimeM, boottimeS = divmod(boottime, 60)
                boottimeH, boottimeM = divmod(boottimeM, 60)
                boottimeText = str(boottimeH) + "h" + str(boottimeM) + "m" + str(boottimeS) + "s"
                text = "启动时间:" + boottimeText + "  CPU使用率:" + str(psutil.cpu_percent()) + "%"
                if historyBurnInTime != 0:
                    totalBurnInTime=boottime+historyBurnInTime
                    totalBurnInTimeM, totalBurnInTimeS = divmod(totalBurnInTime, 60)
                    totalBurnInTimeH, totalBurnInTimeM = divmod(totalBurnInTimeM, 60)
                    totalBurnInTimeText = str(totalBurnInTimeH) + "h" + str(totalBurnInTimeM) + "m" + str(totalBurnInTimeS) + "s"
                    text = "启动时间:" + boottimeText +"  累计运行时间:" + totalBurnInTimeText +"  CPU使用率:" + str(psutil.cpu_percent()) + "%"
                self.LAB_Title.config(text=text)
                if self.tempErr < 5:
                    code, ref = subprocess.getstatusoutput("bash sh/getcoretemp.sh")
                    if code != 0:
                        self.LogError(ref)
                        raise Exception(ref) 
                    self.CPUCoreTemp = int(float(open("/tmp/psboxcpucoretemp", "r").readline().strip()))
                    if self.MaxCPUCoreTemp < self.CPUCoreTemp:
                        self.MaxCPUCoreTemp = self.CPUCoreTemp
                    self.BTN_CPUTemp.config(text="CPU温度:" + str(self.CPUCoreTemp) + "\n最高温度:" + str(self.MaxCPUCoreTemp))
                    if self.CPUCoreTemp > self.cpuWarnTemp:
                        self.BTN_CPUTemp.config(bg="red", fg='white')
                        self.LogError('CPU温度过高:' + str(self.CPUCoreTemp))
                    self.tempErr = 0
                if self.tempErr == 5:
                    self.tempErr+=1
                    self.LogAuto("温度读取错误连续超过5次，关闭温度检测")
            except Exception:
                self.tempErr=self.tempErr+1
            self.SaveTestState()

    # 重置温度按钮
    def ResetCPUTemp(self):
        self.LogError("重置温度检测数据")
        self.BTN_CPUTemp.config(bg="green", fg='white')
        self.tempErr = 0
        self.MaxCPUCoreTemp = 0



    # 从MES获取主机SN
    def GetMESSN(self):
        def asyncTask():
            code =self.RunTestScriptSync("获取主机SN",self.BTN_GetMESSN,"sh/getmessn.sh")
            if code == 0:
                self.TXT_SN.delete(0,'end')
                self.TXT_SN.insert(0,open('SN', 'r').read())
                self.BTN_XXDU.invoke()
        threading.Thread(target=asyncTask, daemon=True).start()



    # 稳定性测试
    def StressTest(self):
        if self.BTN_Stress.cget("text") == "稳定性测试":
            subprocess.Popen("sh sh/startstress.sh", shell=True)
            self.BTN_Stress.config(text="稳定性测试\n运行中...")
            self.LogAuto("开始稳定性测试")
            self.BTN_Stress.config(bg="green", fg='white',state=tkinter.NORMAL)
        else:
            subprocess.Popen("sh sh/stopstress.sh", shell=True)
            self.BTN_Stress.config(text="稳定性测试")
            self.LogError("停止稳定性测试")
            self.BTN_Stress.config(bg="red", fg='white')


    # 稳定性测试进程监控
    def StressCheck(self):
        while True:
            time.sleep(2)
            if self.BTN_Stress.cget("text")=="稳定性测试\n运行中...":
                code, ref = subprocess.getstatusoutput("bash sh/checkstress.sh")
                if code == 0:
                    self.BTN_UploadTestLog.config(state=tkinter.NORMAL)
                else:
                    self.BTN_Stress.config(text="稳定性测试")
                    self.LogError("稳定性测试异常停止\n"+ref)
                    self.BTN_Stress.config(bg="red", fg='white')
                    self.BTN_UploadTestLog.config(state=tkinter.DISABLED)


    errorPattern = re.compile(r'err|fail|fatal|错误|失败', re.IGNORECASE)
    infoPattern = re.compile(r'info|信息', re.IGNORECASE)
    debugPattern = re.compile(r'debug|调试', re.IGNORECASE)

    # 按关键字自动分级记录日志
    def LogAuto(self, logMsg):    
        logMsgStr = str(logMsg)
        if self.errorPattern.search(logMsgStr):
            self.LogError(logMsg)
        elif self.infoPattern.search(logMsgStr):
            self.LogInfo(logMsg)
        elif self.debugPattern.search(logMsgStr):
            self.LogDebug(logMsg)
        else:
            self.LogInfo(logMsg)

    # 写日志到文件和界面
    def Log(self, level, logMsg, tag):
        logMsg = DatetimeNowStr() + "-[" + level + "]:" + str(logMsg)
        with open('TestLog/Logs.log', 'a') as file: file.write(logMsg+"\n")
        self.TXT_LOG.insert(tkinter.END, logMsg + "\n", tag)
        self.TXT_LOG.see("end")

    def LogError(self, logMsg):
        self.Log("ERROR", logMsg, 'error')

    def LogInfo(self, logMsg):
        self.Log("INFO", logMsg, 'info')

    def LogDebug(self, logMsg):
        if Config.Read("psbox", "debug") == '1':
            self.Log("DEBUG", logMsg, 'debug')

    # 异步运行测试脚本(子线程，可选回调)
    def RunTestScriptAsync(self,TestName,TestButton, TestScript, callback=None):
            def run():
                code = self.RunTestScriptSync(TestName,TestButton,TestScript)
                if callback:
                    callback(code)
            task = threading.Thread(daemon=True,target=run)
            task.start()

    # 同步运行测试脚本，返回退出码
    def RunTestScriptSync(self,TestName,TestButton, TestScript):
        open('Tester', 'w').write(self.TXT_User.get().strip())
        open('SN', 'w').write(self.TXT_SN.get().strip())
        self.LogAuto(TestName+":开始")
        TestButton.config(bg="yellow", fg='black',state=tkinter.DISABLED)
        process = subprocess.Popen("bash "+TestScript, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, shell=True,encoding="utf8")
        try:
            for line in iter(process.stdout.readline, ''):
                if len(line.strip())>0:
                    self.LogAuto(f"{line.strip()}")
                    time.sleep(0.005)
            process.stdout.close()
            code = process.wait()
            if code == 0:
                self.LogAuto(TestName+"成功")
                TestButton.config(bg="green", fg='white',state=tkinter.NORMAL)
            else:
                self.LogError(TestName+"失败")
                TestButton.config(bg="red", fg='white',state=tkinter.NORMAL)
            return code
        except Exception as e:
            self.LogError(e)
            TestButton.config(bg="red", fg='white',state=tkinter.NORMAL)
            return -1


    # 遍历所有按钮
    def AllButtons(self):
        def traverse(widgets):
            for widget in widgets:
                if widget.winfo_class() == 'Button':
                    yield widget
                yield from traverse(widget.winfo_children())
        return traverse(self.Form.winfo_children())

    # 保存测试状态(状态未变化时不写盘)
    def SaveTestState(self):
        colors = {}
        for btn in self.AllButtons():
            name = btn.winfo_name()
            if name:
                colors[name] = {'bg': btn.cget('bg'), 'fg': btn.cget('fg')}
        if colors == self.TestStateCache:
            return
        self.TestStateCache = colors
        with open('TestState.json', 'w') as f:
            json.dump(colors, f)

    # 加载测试状态
    def LoadTestState(self):
        if not os.path.exists('TestState.json'):
            return
        with open('TestState.json', 'r') as f:
            colors = json.load(f)
        for btn in self.AllButtons():
            name = btn.winfo_name()
            if name in colors:
                btn.config(bg=colors[name]['bg'], fg=colors[name]['fg'])

    # 检查测试项是否全部通过，返回未通过项名称，全部通过返回None
    def GetUnpassedCheck(self):
        for name, btn in self.CheckItems.items():
            if btn.cget('bg') != 'green':
                return name
        return None

    # 上传测试记录
    def UploadTestLog(self):
        unpassed = self.GetUnpassedCheck()
        if unpassed:
            self.LogError("存在未通过测试项，无法上传测试日志:"+unpassed)
            return
        def onCheck(code):
            if code != 0:
                self.LogError("上传前检查失败，无法开始上传测试日志")
                return
            self.RunTestScriptAsync("上传测试日志",self.BTN_UploadTestLog,"sh/uploadlog.sh")
        self.RunTestScriptAsync("上传前检查",self.BTN_UploadTestLog,"sh/uploadlogcheck.sh",onCheck)

    # 老化4H自动关机
    def AgingTest(self):
        # 检查上传测试记录条件是否满足(与上传测试日志按钮相同)
        unpassed = self.GetUnpassedCheck()
        if unpassed:
            self.LogError("存在未通过测试项，无法开始老化测试:"+unpassed)
            return
        def onCheck(code):
            if code != 0:
                self.LogError("上传前检查失败，无法开始老化4H自动关机")
                return
            self.LogAuto("开始老化4H自动关机测试")
            self.RunTestScriptAsync("老化4H自动关机",self.BTN_Aging,"sh/aging4h.sh")
        self.RunTestScriptAsync("上传前检查",self.BTN_Aging,"sh/uploadlogcheck.sh",onCheck)


    # 获取信息
    def GetInfo(self):
        def asyncTask():
            open('Tester', 'w').write(self.TXT_User.get().strip())
            open('SN', 'w').write(self.TXT_SN.get().strip())
            code, ref = subprocess.getstatusoutput("bash sh/getinfo.sh")
            if code == 0:
                self.BTN_XXDU.config(bg="green", fg='white',state=tkinter.NORMAL)
                self.LogAuto("信息读取成功")
                self.BTN_CheckBiosVer.invoke()
                self.RunTestScriptSync("配置核对",self.BTN_CheckInfo,"sh/checkinfo.sh")
                self.RunTestScriptSync("配置核对2",self.BTN_CheckInfo2,"sh/checkinfo2.sh")
            else:
                self.BTN_XXDU.config(bg="red", fg='white',state=tkinter.NORMAL)
                self.LogError("信息读取失败\n" + ref)
        threading.Thread(target=asyncTask, daemon=True).start()

    # 带标志自动运行测试项目
    def AutoRunTestScriptWithFlag(self,TestName,TestButton, TestScript):
        if os.path.exists(TestScript+'.autorun'):
            self.RunTestScriptSync(TestName,TestButton,TestScript)

MainForm()
