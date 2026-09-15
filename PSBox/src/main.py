# -*-coding:utf-8-*-
import datetime
import io
import tkinter
import tkinter.messagebox
import tkinter.font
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



def ShowCameraTest(image_file="/tmp/00000001.png"):

    result = {"code": 1}

    def on_retry():
        Capture()

    def on_pass():
        result["code"] = 0
        window.destroy()

    def on_fail():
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
    image_ref = {"photo": None}


    image_label = tkinter.Label(window)
    image_label.place(x=0, y=0)


    def Capture():

        code, ref = subprocess.getstatusoutput(
            "cd /tmp/ && mplayer -vo png -frames 1 tv://"
        )

        if code != 0:
            print(ref)
            return


        if not os.path.exists(image_file):
            print("拍照失败")
            return


        try:
            photo = tkinter.PhotoImage(file=image_file)

            image_ref["photo"] = photo

            image_label.configure(
                image=photo
            )

        except Exception as e:
            print("图片加载失败:", e)



    tkinter.Button(
        window,
        text="重试",
        bg="whitesmoke",
        command=on_retry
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
        command=on_pass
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
        command=on_fail
    ).place(
        x=700,
        y=800,
        width=100,
        height=40
    )

    Capture()
    window.mainloop()
    return result["code"]



def ShowAudioTest(sample_image="sample.png",result_image="TestLog/AudioTest.png"):

    result = {"code": -1}

    def on_pass():
        result["code"] = 0
        window.destroy()

    def on_fail():
        result["code"] = -1
        window.destroy()


    DefaultFont = "NotoSans"
    DefFont = (DefaultFont, 15)

    window = tkinter.Tk()
    window.wm_attributes('-topmost', 1)
    window.geometry("700x414")
    window.overrideredirect(True)

    screen_width = window.winfo_screenwidth()
    screen_height = window.winfo_screenheight()

    window.geometry("+%d+%d" %
                    (int((screen_width - 640) / 2),
                     int((screen_height - 414) / 2)))


    # 保存图片引用，防止被GC回收
    images = []


    upper_frame = tkinter.Frame(window)
    upper_frame.pack(
        side=tkinter.TOP,
        fill=tkinter.BOTH,
        expand=True
    )

    lower_frame = tkinter.Frame(window)
    lower_frame.pack(
        side=tkinter.BOTTOM,
        fill=tkinter.BOTH,
        expand=True
    )


    frame1 = tkinter.Frame(upper_frame)
    frame1.pack(
        side=tkinter.TOP,
        padx=5,
        pady=5
    )

    tkinter.Label(
        frame1,
        text="音频样本",
        font=DefFont
    ).pack()


    # 直接使用tkinter读取PNG
    photo1 = tkinter.PhotoImage(file=sample_image)
    images.append(photo1)

    tkinter.Label(
        frame1,
        image=photo1
    ).pack()



    frame2 = tkinter.Frame(upper_frame)
    frame2.pack(
        side=tkinter.TOP,
        padx=5,
        pady=5
    )

    tkinter.Label(
        frame2,
        text="测试结果",
        font=DefFont
    ).pack()


    photo2 = tkinter.PhotoImage(file=result_image)
    images.append(photo2)

    tkinter.Label(
        frame2,
        image=photo2
    ).pack()



    tkinter.Button(
        lower_frame,
        text="测试通过",
        width=15,
        height=3,
        font=DefFont,
        bg="whitesmoke",
        command=on_pass
    ).pack(
        side=tkinter.LEFT,
        expand=True
    )


    tkinter.Button(
        lower_frame,
        text="测试失败",
        width=15,
        height=3,
        font=DefFont,
        bg="whitesmoke",
        command=on_fail
    ).pack(
        side=tkinter.RIGHT,
        expand=True
    )


    window.mainloop()

    return result["code"]



print(sys.argv)

if len(sys.argv) > 1:
    name = sys.argv[1]

    if name == "AudioTest":
        result_image = "TestLog/AudioTest" + sys.argv[2] + ".png"
        result = ShowAudioTest(sample_image="sample.png",result_image=result_image)
        sys.exit(result)

    if name == "CameraTest":
        result = ShowCameraTest()
        sys.exit(result)

IniConf = configparser.ConfigParser()


if getattr(sys, 'frozen', False):
    BasePath = os.path.dirname(sys.executable)
else:
    BasePath = os.path.dirname(os.path.realpath(__file__))

IniPath = os.path.join(BasePath, "config.ini")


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
        self.Form.title("PSBox For Linux")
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
            self.BTN_XXDU.invoke()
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

        self.BTN_XXDU = tkinter.Button(self.Form, text="信息读取", font=DefFont, bg="whitesmoke", command=self.GetInfo)
        self.BTN_XXDU.place(x=600, y=6, width=140, height=33)

        self.AgingProcess =None
        # 老化4H自动关机
        self.BTN_Aging = tkinter.Button(self.Form, text="老化4H自动关机", font=DefFont, bg="whitesmoke", command=self.AgingTest)
        self.BTN_Aging.place(x=1060, y=6, width=140, height=33)

        # 配置核对
        self.BTN_pzhd = tkinter.Button(self.Form, text="配置核对", font=DefFont, bg="whitesmoke", command=lambda: self.RunTestScript("配置核对",self.BTN_pzhd,"sh/checkinfo.sh"))
        self.BTN_pzhd.place(x=10, y=50, width=140, height=60)

        # USB检测
        self.BTN_USB = tkinter.Button(self.Form, text="USB检测", font=DefFont, bg="whitesmoke")
        self.BTN_USB.config(command=lambda: self.RunTestScript("USB检测",self.BTN_USB,"sh/checkusb.sh"))
        self.BTN_USB.place(x=160, y=50, width=140, height=60)

        # 网口检测
        self.BTN_Net = tkinter.Button(self.Form, text="网络检测", font=DefFont, bg="whitesmoke")
        self.BTN_Net.config(command=lambda: self.RunTestScript("网络检测",self.BTN_Net,"sh/mestest.sh"))
        self.BTN_Net.place(x=310, y=50, width=140, height=60)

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

        # DVD测试
        self.BTN_DvdTest = tkinter.Button(self.Form, text="DVD在位测试", font=DefFont, bg="whitesmoke")
        self.BTN_DvdTest.config(command=lambda: self.RunTestScript("DVD在位测试",self.BTN_DvdTest,"sh/checkdvd.sh"))
        self.BTN_DvdTest.place(x=910, y=50, width=140, height=60)
        
        # 上传测试日志
        self.BTN_UploadTestLog = tkinter.Button(self.Form, text="上传测试日志", font=DefFont, bg="whitesmoke")
        self.BTN_UploadTestLog.config(command=self.UploadTestLog)
        self.BTN_UploadTestLog.place(x=1060, y=50, width=140, height=60)

        # 声音环回测试
        self.BtnAudioTest = tkinter.Button(self.Form, text="后置音频\n环回测试", font=DefFont, bg="whitesmoke")
        self.BtnAudioTest.config(command=lambda: self.RunTestScript("后置音频环回测试",self.BtnAudioTest,"sh/AudioTest.sh 后置音频环回测试"))
        self.BtnAudioTest.place(x=10, y=115, width=140, height=60)

        # 声音环回测试2
        self.BtnAudioTest2 = tkinter.Button(self.Form, text="前置音频\n环回测试", font=DefFont, bg="whitesmoke")
        self.BtnAudioTest2.config(command=lambda: self.RunTestScript("前置音频环回测试",self.BtnAudioTest2,"sh/AudioTest.sh 前置音频环回测试"))
        self.BtnAudioTest2.place(x=160, y=115, width=140, height=60)

        #写入SSN
        self.BtnSSNWrite = tkinter.Button(self.Form, text="写入SSN", font=DefFont, bg="whitesmoke")
        self.BtnSSNWrite.config(command=lambda: self.RunTestScript("写入SSN",self.BtnSSNWrite,"sh/writessn.sh"))
        self.BtnSSNWrite.place(x=310, y=115, width=140, height=60)

        # 摄像头测试
        #self.BtnCameraTest = tkinter.Button(self.Form, text="摄像头测试", font=DefFont, bg="whitesmoke")
        #self.BtnCameraTest.config(command=lambda: self.RunTestScript("摄像头测试",self.BtnCameraTest," -c 'python3 cameratest.py'"))
        #self.BtnCameraTest.place(x=460, y=115, width=140, height=60)

        # 硬盘分区
        self.BtnDiskInit = tkinter.Button(self.Form, text="硬盘分区", font=DefFont, bg="whitesmoke")
        self.BtnDiskInit.config(command=lambda: self.RunTestScript("硬盘分区",self.BtnDiskInit,"sh/initdisk.sh"))
        self.BtnDiskInit.place(x=460, y=115, width=140, height=60)

        # Smart
        self.BTN_diskinifo = tkinter.Button(self.Form, text="Smart测试", font=DefFont, bg="whitesmoke")
        self.BTN_diskinifo.config(command=lambda: self.RunTestScript("Smart测试",self.BTN_diskinifo,"sh/checksmart.sh"))
        self.BTN_diskinifo.place(x=610, y=115, width=140, height=60)
        
        # BIOS
        self.BTN_CheckBiosVer = tkinter.Button(self.Form, text="BIOS核对", font=DefFont, bg="whitesmoke")
        self.BTN_CheckBiosVer.config(command=lambda: self.RunTestScript("BIOS测试",self.BTN_CheckBiosVer,"sh/checkbiosver.sh"))
        self.BTN_CheckBiosVer.place(x=760, y=115, width=140, height=60)
        self.CheckSuccess[self.BTN_CheckBiosVer.cget('text')]=self.BTN_CheckBiosVer
        
        if (os.path.exists("TESTOS")):
            # 测试模式下
            self.BTN_ExitTestMode = tkinter.Button(self.Form, text="退出测试模式", font=DefFont, bg="whitesmoke",command=lambda: self.RunTestScript("退出测试模式",self.BTN_ExitTestMode,"sh/exittestmode.sh"))
            self.BTN_ExitTestMode.place(x=1060, y=180, width=140, height=60)
        else:
            # 清除测试软件
            self.BTN_Clear = tkinter.Button(self.Form, text="清除测试软件", font=DefFont, bg="whitesmoke",command=lambda:os.system("bash sh/clear.sh"))
            self.BTN_Clear.place(x=910, y=115, width=140, height=60)

            # 清除并关机
            self.BTN_ClearAndShutdown = tkinter.Button(self.Form, text="清除并关机", font=DefFont, bg="whitesmoke",command=lambda:os.system("bash sh/clearandshutdown.sh"))
            self.BTN_ClearAndShutdown.place(x=1060, y=115, width=140, height=60)
            

        # DVD-RW测试
        self.BTN_DVRRW = tkinter.Button(self.Form, text="DVD-RW测试", font=DefFont, bg="whitesmoke")
        self.BTN_DVRRW.config(command=lambda: self.RunTestScript("DVD-RW测试",self.BTN_DVRRW,"sh/dvdrwtest.sh"))
        self.BTN_DVRRW.place(x=10, y=180, width=140, height=60)

        self.BTN_Iperf3Test = tkinter.Button(self.Form, text="网卡数据传输测试1", font=DefFont, bg="whitesmoke")
        self.BTN_Iperf3Test.config(command=lambda: self.RunTestScript("网卡数据传输检测1",self.BTN_Iperf3Test,"sh/testdownload.sh"))
        self.BTN_Iperf3Test.place(x=160, y=180, width=140, height=60)

        # 获取主机SN
        self.BTN_GetMESSN = tkinter.Button(self.Form, text="获取主机SN", font=DefFont, bg="whitesmoke")
        self.BTN_GetMESSN.config(command=self.GetMESSN)
        self.BTN_GetMESSN.place(x=310, y=180, width=140, height=60)

        # 串口测试
        self.BTN_SenialTest = tkinter.Button(self.Form, text="串口测试", font=DefFont, bg="whitesmoke")
        self.BTN_SenialTest.config(command=lambda: self.RunTestScript("串口测试",self.BTN_SenialTest,"sh/testserial.sh"))
        self.BTN_SenialTest.place(x=460, y=180, width=140, height=60)

        # PGM9000写入DMI
        self.BTN_M900_DMI = tkinter.Button(self.Form, text="PGM900写入DMI", font=DefFont, bg="whitesmoke")
        self.BTN_M900_DMI.config(command=lambda: self.RunTestScript("PGM900写入DMI",self.BTN_M900_DMI,"sh/M900DMI.sh"))
        self.BTN_M900_DMI.place(x=610, y=180, width=140, height=60)

        # 配置核对2
        self.BTN_CHECKINFO2 = tkinter.Button(self.Form, text="配置核对2", font=DefFont, bg="whitesmoke")
        self.BTN_CHECKINFO2.config(command=lambda: self.RunTestScript("配置核对2",self.BTN_CHECKINFO2,"sh/checkinfo2.sh"))
        self.BTN_CHECKINFO2.place(x=760, y=180, width=140, height=60)
        self.CheckSuccess[self.BTN_CHECKINFO2.cget('text')]=self.BTN_CHECKINFO2

        # 清除测试状态
        self.BtnClearTestState = tkinter.Button(self.Form, text="清除测试状态", font=DefFont, bg="whitesmoke")
        self.BtnClearTestState.config(command=lambda: os.system("bash sh/clearteststate.sh"))
        self.BtnClearTestState.place(x=910, y=180, width=140, height=60)

        # 重启测试
        self.BTN_REBOOT_TEST = tkinter.Button(self.Form, text="重启测试", font=DefFont, bg="whitesmoke")
        self.BTN_REBOOT_TEST.config(command=lambda: self.RunTestScript("重启测试",self.BTN_REBOOT_TEST,"sh/testreboot.sh force"))
        self.BTN_REBOOT_TEST.place(x=1060, y=180, width=140, height=60)
        

        # 温度监控线程启动
        _thread.start_new_thread(self.SubThread, ())
        # 稳定性测试监控线程启动
        _thread.start_new_thread(self.StressCheck, ())
        # 加载保存的颜色
        try:
            self.LoadTestState() 
        except:
            self.Log_Error("加载测试状态失败")

        self.BTN_Net.invoke()
        self.BTN_diskinifo.invoke()
        self.BTN_OSActive.invoke()
        self.TXT_User.focus_set()
        self.BTN_Stress.invoke()
        if (os.path.exists("SN")):
            self.BTN_pzhd.invoke()
            self.BTN_CHECKINFO2.invoke()
        self.TXT_User.focus_set()
        

        # 显示上次老化测试结果，失败时弹窗，但不阻塞主线程
        if os.path.exists("AgingResult"):
            AgingResult = open("AgingResult", 'r').read().strip()
            if AgingResult.startswith("PASS"):
                self.Log_Auto("上次老化测试结果:" + AgingResult)
            else:
                self.Log_Error("上次老化测试结果:" + AgingResult)
                if AgingResult.startswith("RUNNING"):
                    AgingResult = "上次老化测试异常中断(运行中断电或被强制终止)\n" + AgingResult
                    self.Log_Error("上次老化测试结果:" + AgingResult)   

        self.Form.mainloop()
        os.system("bash sh/exitcommand.sh")
        exit(0)


    def SubThread(self):
        # 需要重启测试项目自动运行，必须放在子线程，否则会阻塞主线程，无法显示窗口
        self.AutoRunTestScriptWithFlag("重启测试",self.BTN_REBOOT_TEST,"sh/testreboot.sh")
        self.temperr = 0
        self.MaxCPUCoreTemp = 0
        self.cpuwarntemp = int(Config.Read("psbox", "cpuwarntemp"))
        self.Log_Auto("开始温度监控")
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
                    self.Log_Auto("温度读取错误连续超过5次，关闭温度检测")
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
                self.BTN_XXDU.invoke()
        threading.Thread(target=async_task, daemon=True).start()



    # 稳定性测试
    def StressTest(self):
        if (self.BTN_Stress.cget("text") == "稳定性测试"):
            os.system("sh sh/startstress.sh")
            self.BTN_Stress.config(text="稳定性测试\n运行中...")
            self.Log_Auto("开始稳定性测试")
            self.BTN_Stress.config(bg="green", fg='white',state=tkinter.NORMAL)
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


    error_pattern = re.compile(r'err|fail|fatal|错误|失败', re.IGNORECASE)
    info_pattern = re.compile(r'info|信息', re.IGNORECASE)
    debug_pattern = re.compile(r'debug|调试', re.IGNORECASE)

    def Log_Auto(self, logmsg):    
        logmsg_str = str(logmsg)
        if self.error_pattern.search(logmsg_str):
            self.Log_Error(logmsg)
        elif self.info_pattern.search(logmsg_str):
            self.Log_Info(logmsg)
        elif self.debug_pattern.search(logmsg_str):
            self.Log_Debug(logmsg)
        else:
            self.Log_Info(logmsg)

    def Log_Error(self, logmsg):
        LogMsg = DatetimeNowStr() + "-[ERROR]:" + str(logmsg)
        with open('TestLog/Logs.log', 'a') as file: file.write(LogMsg+"\n")
        self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'error')
        self.TXT_LOG.see("end")

    def Log_Info(self, logmsg):
        LogMsg = DatetimeNowStr() + "-[INFO]:" + str(logmsg)
        with open('TestLog/Logs.log', 'a') as file: file.write(LogMsg+"\n")
        self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'info')
        self.TXT_LOG.see("end")

    def Log_Debug(self, logmsg):
        if (Config.Read("psbox", "debug") == '1'):
            LogMsg = DatetimeNowStr() + "-[DEBUG]:" + str(logmsg)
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
        self.Log_Auto(TestName+":开始")
        TestButton.config(bg="yellow", fg='black',state=tkinter.DISABLED)
        process = subprocess.Popen("bash "+TestScript, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, shell=True,encoding="utf8")
        try:
            for line in iter(process.stdout.readline, ''):
                if(len(line.strip())>0):
                    self.Log_Auto(f"{line.strip()}")
                    time.sleep(0.005)
            process.stdout.close()
            code = process.wait()
            if (code == 0):
                self.Log_Auto(TestName+"成功")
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
        code =self.RunTestScriptExt("上传前检查",self.BTN_UploadTestLog,"sh/uploadlogcheck.sh");
        if (code != 0):
            self.Log_Error("上传前检查失败，无法开始老化测试")
            return
        self.RunTestScript("上传测试日志",self.BTN_UploadTestLog,"sh/uploadlog.sh")

    # 老化4H自动关机
    def AgingTest(self):
        # 检查上传测试记录条件是否满足(与上传测试日志按钮相同)
        for btn in self.CheckSuccess:
            if(self.CheckSuccess[btn].cget('bg') != 'green'):
                self.Log_Error("存在未通过测试项，无法开始老化测试:"+btn)
                return
        if (self.AgingProcess and self.AgingProcess.poll() is None):
            self.Log_Error("老化测试正在运行中")
            return
        code =self.RunTestScriptExt("上传前检查",self.BTN_Aging,"sh/uploadlogcheck.sh");
        if (code != 0):
            self.Log_Error("上传前检查失败，无法开始老化测试")
            return
        open('Tester', 'w').write(self.TXT_User.get().strip())
        open('SN', 'w').write(self.TXT_SN.get().strip())
        self.Log_Auto("开始老化4H自动关机测试")
        self.RunTestScript("老化4H自动关机",self.BTN_Aging,"sh/aging4h.sh")


    # 获取信息
    def GetInfo(self):
        open('Tester', 'w').write(self.TXT_User.get().strip())
        open('SN', 'w').write(self.TXT_SN.get().strip())
        code, ref = subprocess.getstatusoutput("bash sh/getinfo.sh")
        if (code == 0):
            self.BTN_XXDU.config(bg="green", fg='white',state=tkinter.NORMAL)
            self.Log_Auto("信息读取成功")
            self.BTN_CheckBiosVer.invoke()
            self.RunTestScriptExt("配置核对",self.BTN_pzhd,"sh/checkinfo.sh")
            self.RunTestScriptExt("配置核对2",self.BTN_CHECKINFO2,"sh/checkinfo2.sh")
        else:
            self.BTN_XXDU.config(bg="red", fg='white',state=tkinter.NORMAL)
            self.Log_Error("信息读取失败\n" + ref)
            
    # 带标志自动运行测试项目
    def AutoRunTestScriptWithFlag(self,TestName,TestButton, TestScript):
        if os.path.exists(TestScript+'.autorun'):
            self.RunTestScriptExt(TestName,TestButton,TestScript)    

MainForm()