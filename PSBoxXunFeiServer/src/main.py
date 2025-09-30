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
        self.Form.title("PSBox For Linux 讯飞炽宇工作站 2025.9.19")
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

        # USB检测
        self.BTN_USB = tkinter.Button(self.Form, text="USB检测", font=DefFont, bg="whitesmoke")
        self.BTN_USB.config(command=lambda: self.RunTestScript("USB检测",self.BTN_USB,"sh/checkusb.sh"))
        self.BTN_USB.place(x=310, y=50, width=140, height=60)
        self.CheckSuccess[self.BTN_USB.cget('text')]=self.BTN_USB

        # 硬盘压力
        self.BTN_DISK_FIO = tkinter.Button(self.Form, text="硬盘压力", font=DefFont, bg="whitesmoke")
        self.BTN_DISK_FIO.config(command=lambda: self.RunTestScript("硬盘压力",self.BTN_DISK_FIO,"sh/fiotest.sh"))
        self.BTN_DISK_FIO.place(x=460, y=50, width=140, height=60)
        self.CheckSuccess[self.BTN_DISK_FIO.cget('text')]=self.BTN_DISK_FIO

        # 系统激活
        #self.BTN_OSActive = tkinter.Button(self.Form, text="系统激活", font=DefFont, bg="whitesmoke")
        #self.BTN_OSActive.config(command=lambda: self.RunTestScript("激活检测",self.BTN_OSActive,"sh/checkactive.sh"))
        #self.BTN_OSActive.place(x=460, y=50, width=140, height=60)

        # 稳定性测试
        self.BTN_Stress = tkinter.Button(self.Form, text="稳定性测试", font=DefFont, bg="whitesmoke",command=self.StressTest)
        self.BTN_Stress.place(x=610, y=50, width=140, height=60)

        # CPU温度
        self.Btn_CPUTemp = tkinter.Button(self.Form, text="CPU温度", font=DefFont, bg="green", fg="white",command=self.BtnCPUTempPress)
        self.Btn_CPUTemp.place(x=760, y=50, width=140, height=60)
        self.CheckSuccess[self.Btn_CPUTemp.cget('text')]=self.Btn_CPUTemp

        # 风扇服务
        self.BTN_CheckFan = tkinter.Button(self.Form, text="风扇服务检查", font=DefFont, bg="whitesmoke")
        self.BTN_CheckFan.config(command=lambda: self.RunTestScript("风扇服务检查",self.BTN_CheckFan,"sh/checkfan.sh"))
        self.BTN_CheckFan.place(x=910, y=50, width=140, height=60)
        self.CheckSuccess[self.BTN_CheckFan.cget('text')]=self.BTN_CheckFan
        
        # 上传测试日志
        self.BTN_UploadTestLog = tkinter.Button(self.Form, text="上传测试日志", font=DefFont, bg="whitesmoke")
        self.BTN_UploadTestLog.config(command=self.UploadTestLog)
        self.BTN_UploadTestLog.place(x=1060, y=50, width=140, height=60)

        # 昇腾HDK套件检测
        self.BTN_CHECK_NPU = tkinter.Button(self.Form, text="昇腾HDK套件检测", font=DefFont, bg="whitesmoke")
        self.BTN_CHECK_NPU.config(command=lambda: self.RunTestScript("昇腾HDK套件检测",self.BTN_CHECK_NPU,"sh/checknpu.sh"))
        self.BTN_CHECK_NPU.place(x=10, y=115, width=140, height=60)
        self.CheckSuccess[self.BTN_CHECK_NPU.cget('text')]=self.BTN_CHECK_NPU

        # 声音环回测试2
        self.BtnAudioTest2 = tkinter.Button(self.Form, text="前置音频\n环回测试", font=DefFont, bg="whitesmoke")
        self.BtnAudioTest2.config(command=lambda: self.RunTestScript("前置音频环回测试",self.BtnAudioTest2,"AudioTest.sh 前置音频环回测试"))
        self.BtnAudioTest2.place(x=160, y=115, width=140, height=60)
        self.CheckSuccess[self.BtnAudioTest2.cget('text')]=self.BtnAudioTest2

        # 重启测试
        self.BTN_REBOOT_TEST = tkinter.Button(self.Form, text="重启测试", font=DefFont, bg="whitesmoke")
        self.BTN_REBOOT_TEST.config(command=lambda: self.RunTestScript("重启测试",self.BTN_REBOOT_TEST,"sh/testreboot.sh force"))
        self.BTN_REBOOT_TEST.place(x=310, y=115, width=140, height=60)
        self.CheckSuccess[self.BTN_REBOOT_TEST.cget('text')]=self.BTN_REBOOT_TEST

        # 大模型服务检测
        self.BTN_XFCHECK = tkinter.Button(self.Form, text="大模型服务检测", font=DefFont, bg="whitesmoke")
        self.BTN_XFCHECK.config(command=lambda: self.RunTestScript("大模型服务检测",self.BTN_XFCHECK,"sh/xfcheck.sh"))
        self.BTN_XFCHECK.place(x=460, y=115, width=140, height=60)
        self.CheckSuccess[self.BTN_XFCHECK.cget('text')]=self.BTN_XFCHECK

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

        #NPU FW安装
        self.BTN_NPU_FW = tkinter.Button(self.Form, text="NPU升级", font=DefFont, bg="whitesmoke")
        self.BTN_NPU_FW.config(command=lambda: self.RunTestScript("NPU升级",self.BTN_NPU_FW,"sh/npufw.sh"))
        self.BTN_NPU_FW.place(x=10, y=180, width=140, height=60)
        self.CheckSuccess[self.BTN_NPU_FW.cget('text')]=self.BTN_NPU_FW

        # 网卡数据传输测试
        self.BTN_Iperf3Test = tkinter.Button(self.Form, text="网卡数据传输测试", font=DefFont, bg="whitesmoke")
        self.BTN_Iperf3Test.config(command=lambda: self.RunTestScript("网卡数据传输测试",self.BTN_Iperf3Test,"sh/testdownload.sh"))
        self.BTN_Iperf3Test.place(x=160, y=180, width=140, height=60)
        self.CheckSuccess[self.BTN_Iperf3Test.cget('text')]=self.BTN_Iperf3Test

        # 获取主机SN
        self.BTN_GetMESSN = tkinter.Button(self.Form, text="获取主机SN", font=DefFont, bg="whitesmoke")
        self.BTN_GetMESSN.config(command=self.GetMESSN)
        self.BTN_GetMESSN.place(x=310, y=180, width=140, height=60)

        # 系统环境检测
        self.BTB_SYS_TEST = tkinter.Button(self.Form, text="系统环境检测", font=DefFont, bg="whitesmoke")
        self.BTB_SYS_TEST.config(command=lambda: self.RunTestScript("系统环境检测",self.BTB_SYS_TEST,"sh/systemtest.sh"))
        self.BTB_SYS_TEST.place(x=460, y=180, width=140, height=60)
        self.CheckSuccess[self.BTB_SYS_TEST.cget('text')]=self.BTB_SYS_TEST

        # 光口测试
        self.BTN_PING_TEST = tkinter.Button(self.Form, text="光口测试", font=DefFont, bg="whitesmoke")
        self.BTN_PING_TEST.config(command=lambda: self.RunTestScript("光口测试",self.BTN_PING_TEST,"sh/testping.sh"))
        self.BTN_PING_TEST.place(x=610, y=180, width=140, height=60)
        self.CheckSuccess[self.BTN_PING_TEST.cget('text')]=self.BTN_PING_TEST

        # 写入SSN
        self.BTN_WriteSSN = tkinter.Button(self.Form, text="写入SSN", font=DefFont, bg="whitesmoke")
        self.BTN_WriteSSN.config(command=lambda: self.RunTestScript("写入SSN",self.BTN_WriteSSN,"sh/writessn.sh"))
        self.BTN_WriteSSN.place(x=760, y=180, width=140, height=60)
        self.CheckSuccess[self.BTN_WriteSSN.cget('text')]=self.BTN_WriteSSN


        # 清除测试状态
        self.BtnClearTestState = tkinter.Button(self.Form, text="清除测试状态", font=DefFont, bg="whitesmoke")
        self.BtnClearTestState.config(command=lambda: os.system("bash sh/clearteststate.sh"))
        self.BtnClearTestState.place(x=910, y=180, width=140, height=60)


        # 后台线程启动
        _thread.start_new_thread(self.SubTestThread, ())

        # 温度监控线程启动
        _thread.start_new_thread(self.SubThread, ())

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
        self.AutoRunTestScriptWithFlag("重启测试",self.BTN_REBOOT_TEST,"sh/testreboot.sh")
        #self.RunTestScriptExt("网络检测",self.BTN_Net,"sh/mestest.sh")
        self.RunTestScriptExt("Smart测试",self.BTN_diskinifo,"sh/checksmart.sh")
        #self.RunTestScriptExt("激活检测",self.BTN_OSActive,"sh/checkactive.sh")
        self.RunTestScriptExt("NPU固件检查",self.BTN_CHECK_NPU,"sh/checknpu.sh")
        self.RunTestScriptExt("风扇服务检查",self.BTN_CheckFan,"sh/checkfan.sh")
        if (os.path.exists("First.info")):
            self.BTN_pzhd.config(text="配置核对", command=self.CheckInfo)
            self.CheckInfo()
            self.StressTest()
            self.TXT_User.focus_set()

    def SubThread(self):
        self.temperr = 0
        self.MaxCPUCoreTemp = 0
        self.MaxNPUCoreTemp = 0
        self.cpuwarntemp = int(PyUtil.Config.Read("psbox", "cpuwarntemp"))
        self.Log_Info("开始温度监控")
        HistoryBurnInTime = 0
        for filename in os.listdir('TestLog/BurnInLog'):
            filepath = os.path.join('TestLog/BurnInLog', filename)
            if os.path.isdir(filepath):
                continue
            HistoryBurnInTime += int(open(filepath, 'r').read())
        start_time = time.perf_counter()
        end_time = time.perf_counter()
        while (True):
            start_time = time.perf_counter()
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
                    code, ref = subprocess.getstatusoutput("ManFanCtrl -t cpu | sed 's/[CTEMP:]//g'")
                    if (code != 0):
                        self.Log_Error(ref)
                        raise Exception(ref) 
                    self.CPUCoreTemp = float(ref)
                    code, ref = subprocess.getstatusoutput("ManFanCtrl -t 300IDuo | sed 's/[CTEMP:]//g'")
                    if (code != 0):
                        self.Log_Error(ref)
                        raise Exception(ref) 
                    self.NPUCoreTemp = int(float(ref))
                    if (self.MaxCPUCoreTemp < self.CPUCoreTemp):
                        self.MaxCPUCoreTemp = self.CPUCoreTemp
                    if (self.MaxNPUCoreTemp < self.NPUCoreTemp):
                        self.MaxNPUCoreTemp = self.NPUCoreTemp
                    self.Btn_CPUTemp.config(text="CPU:" + str(self.CPUCoreTemp) + "最高:" + str(self.MaxCPUCoreTemp)+"\nNPU:" + str(self.NPUCoreTemp) + "最高:" + str(self.MaxNPUCoreTemp))
                    if (self.CPUCoreTemp > self.cpuwarntemp):
                        self.Btn_CPUTemp.config(bg="red", fg='white')
                        self.Log_Error('CPU温度过高:' + str(self.CPUCoreTemp))
                    if (self.MaxNPUCoreTemp > self.cpuwarntemp):
                        self.Btn_CPUTemp.config(bg="red", fg='white')
                        self.Log_Error('NPU温度过高:' + str(self.MaxNPUCoreTemp))
                    self.temperr = 0
                    with open('TestLog/Temperature.log', 'a') as file: file.write(PyUtil.DatetimeNowStr()+"\t"+str(self.CPUCoreTemp)+"\t"+str(self.NPUCoreTemp)+"\n")
                if (self.temperr == 5):
                    self.temperr+=1
                    self.Log_Info("温度读取错误连续超过5次，关闭温度检测")
            except Exception as e:
                print(f"发生异常: {e}")
                self.temperr=self.temperr+1
            self.SaveTestState()
            end_time = time.perf_counter()
            delta = end_time - start_time
            if delta < 1.0:
                time.sleep(1.0 - delta)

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
            code, ref = subprocess.getstatusoutput("diff --strip-trailing-cr First.info Current.info -U 0 ")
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

    def AutoRunTestScriptWithFlag(self,TestName,TestButton, TestScript):
        if os.path.exists(TestScript+'.autorun'):
            self.RunTestScriptExt(TestName,TestButton,TestScript)


    #手动运行测试项目
    def RunTestScriptExt(self,TestName,TestButton, TestScript):
        if os.path.exists(TestScript+'.pass'):
            self.UnitsAuto[TestName].config(bg="green", fg='white')
            return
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
        def async_task():
            self.BTN_UploadTestLog.config(bg="yellow", fg='black',state=tkinter.DISABLED)
            for btn in self.CheckSuccess:
                if(self.CheckSuccess[btn].cget('bg') != 'green'):
                    self.Log_Error("存在未通过测试项，无法上传测试日志:"+btn)
                    return
            self.RunTestScriptExt("上传测试日志",self.BTN_UploadTestLog,"sh/uploadlog.sh")
        threading.Thread(target=async_task, daemon=True).start()


MainForm()