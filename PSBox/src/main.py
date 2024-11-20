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
import MES
import subprocess
import psutil


class MainForm():
    def __init__(self):
        os.system("bash sh/startupcommand.sh")
        self.PSBoxStartTime = datetime.datetime.now()
        DefaultFont = "NotoSans"
        DefFont = (DefaultFont, 13)
        self.CPUCoreTemp = 0
        self.MaxCPUCoreTemp = 0
        self.Form = tkinter.Tk()
        self.Form.resizable(False, False)
        # self.Form.wm_attributes('-topmost',1)
        # MainForm
        self.Form.title("PSBox For Linux")
        self.Form.iconphoto(False, tkinter.PhotoImage(file="psbox.png"))
        self.Form.geometry('1208x850+50+50')  # width*height+left+top
        # self.Form.config(bg="skyblue")
        # TxtLog
        self.TXT_LOG = tkinter.Text(self.Form)
        self.TXT_LOG.place(x=3, y=272, width=1185, height=540)
        self.TXT_LOG.tag_config('error', foreground='red')  # 设置tag即插入文字的大小,颜色等
        self.TXT_LOG.tag_config('info', foreground='black')  # 设置tag即插入文字的大小,颜色等
        self.TXT_LOG.tag_config('debug', foreground='gray')  # 设置tag即插入文字的大小,颜色等
        self.scroll = tkinter.Scrollbar()
        # 放到窗口的右侧, 填充Y竖直方向
        self.scroll.pack(side=tkinter.RIGHT)
        self.scroll.place(x=1190, y=272, height=540, width=15)
        self.scroll.config(command=self.TXT_LOG.yview)
        self.TXT_LOG.config(yscrollcommand=self.scroll.set)
        self.passwd = open("passwd", "r").readline().strip()
        # 系统信息
        self.LAB_Title = tkinter.Label(self.Form, text="启动时间:", font=DefFont)
        self.LAB_Title.place(x=5, y=812, width=1200)

        def TXT_User_Enter(event):
            self.TXT_SN.focus_set()
            return 'break'


        # 测试员
        tkinter.Label(self.Form, text="测试员:", font=DefFont).place(x=5, y=4)
        self.TXT_User = tkinter.Text(self.Form, font=DefFont, bg="white")
        self.TXT_User.place(x=80, y=7, width=120, height=32)
        self.TXT_User.bind("<Return>", TXT_User_Enter)

        def TXT_SN_Enter(event):
            open('SN', 'w').write(self.TXT_SN.get("1.0", tkinter.END).strip())
            self.CheckBiosVer()
            return 'break'

        # SN
        tkinter.Label(self.Form, text="SN:", font=DefFont).place(x=215, y=4)
        self.TXT_SN = tkinter.Text(self.Form, font=DefFont, bg="white")
        self.TXT_SN.place(x=255, y=7, width=300, height=32)
        self.TXT_SN.bind("<Return>", TXT_SN_Enter)

        # 配置核对
        self.BTN_pzhd = tkinter.Button(self.Form, text="生成首件", font=DefFont, bg="whitesmoke", command=self.CreateFirst)
        self.BTN_pzhd.place(x=10, y=50, width=140, height=70)

        # USB检测
        self.BTN_USB = tkinter.Button(self.Form, text="USB检测", font=DefFont, bg="whitesmoke", command=self.USBTest)
        self.BTN_USB.place(x=160, y=50, width=140, height=70)

        # 网口检测
        self.BTN_Net = tkinter.Button(self.Form, text="网络检测", font=DefFont, bg="whitesmoke", command=self.startping)
        self.BTN_Net.place(x=310, y=50, width=140, height=70)

        # 系统激活
        self.BTN_OSActive = tkinter.Button(self.Form, text="系统激活", font=DefFont, bg="whitesmoke", command=self.Active)
        self.BTN_OSActive.place(x=460, y=50, width=140, height=70)

        # 稳定性测试
        self.BTN_Stress = tkinter.Button(self.Form, text="稳定性测试", font=DefFont, bg="whitesmoke",command=self.StressTest)
        self.BTN_Stress.place(x=610, y=50, width=140, height=70)

        # CPU温度
        self.Btn_CPUTemp = tkinter.Button(self.Form, text="CPU温度", font=DefFont, bg="green", fg="white",command=self.BtnCPUTempPress)
        self.Btn_CPUTemp.place(x=760, y=50, width=140, height=70)

        
        # DVD测试
        self.BTN_DvdTest = tkinter.Button(self.Form, text="DVD测试", font=DefFont, bg="whitesmoke",command=self.DVDTest)
        self.BTN_DvdTest.place(x=910, y=50, width=140, height=70)
        
        # 上传测试日志
        self.BTN_UploadTestLog = tkinter.Button(self.Form, text="上传测试日志", font=DefFont, bg="whitesmoke",command=self.UpLoadTestLog)
        self.BTN_UploadTestLog.place(x=1060, y=50, width=140, height=70)

        # 声音播放
        self.AudioPlay = tkinter.Button(self.Form, text="播放音频", font=DefFont, bg="whitesmoke", command=self.play)
        self.AudioPlay.place(x=10, y=130, width=140, height=70)

        # 声音录制
        self.AudioListen = tkinter.Button(self.Form, text="声音录制", font=DefFont, bg="whitesmoke", command=self.record)
        self.AudioListen.place(x=160, y=130, width=140, height=70)

        # 播放录制音频
        self.AudioRecordPlay = tkinter.Button(self.Form, text="播放录制音频", font=DefFont, bg="whitesmoke",command=self.playrecord)
        self.AudioRecordPlay.place(x=310, y=130, width=140, height=70)

        # 播放录制音频
        self.BtnCameraTest = tkinter.Button(self.Form, text="摄像头测试", font=DefFont, bg="whitesmoke",command=self.CarmeaTest)
        self.BtnCameraTest.place(x=460, y=130, width=140, height=70)

        # Smart
        self.BTN_diskinifo = tkinter.Button(self.Form, text="Smart测试", font=DefFont, bg="whitesmoke",command=self.diskSmart)
        self.BTN_diskinifo.place(x=610, y=130, width=140, height=70)
        
        # BIOS
        self.BTN_CheckBiosVer = tkinter.Button(self.Form, text="BIOS核对", font=DefFont, bg="whitesmoke",command=self.CheckBiosVer)
        self.BTN_CheckBiosVer.place(x=760, y=130, width=140, height=70)
        
        # 清除测试软件
        self.BTN_Clear = tkinter.Button(self.Form, text="清除测试软件", font=DefFont, bg="whitesmoke",command=self.Clear)
        self.BTN_Clear.place(x=910, y=130, width=140, height=70)

        # 清除并关机
        self.BTN_ClearAndShutdown = tkinter.Button(self.Form, text="清除并关机", font=DefFont, bg="whitesmoke",command=self.ClearAndShutdown)
        self.BTN_ClearAndShutdown.place(x=1060, y=130, width=140, height=70)

        # 后台线程启动
        _thread.start_new_thread(self.SubTestThread, ())

        # 后台线程启动
        _thread.start_new_thread(self.SubThread, ())

        self.Form.mainloop()
        os.system("bash sh/exitcommand.sh")
        exit(0)

    def SubTestThread(self):
        # 自动开始测试
        self.diskSmart()
        if (os.path.exists("First.info")):
            self.BTN_pzhd.config(text="配置核对", command=self.CheckInfo)
            self.CheckInfo()
            self.startping()
            self.Active()
            self.StressTest()
            self.TXT_User.focus_set()

    def SubThread(self):
        self.temperr = 0
        self.MaxCPUCoreTemp = 0
        self.cpuwarntemp = int(PyUtil.Config.Read("psbox", "cpuwarntemp"))
        while (True):
            time.sleep(1)
            try:
                boottime = (datetime.datetime.now() - datetime.datetime.fromtimestamp(psutil.boot_time())).seconds
                m, s = divmod(boottime, 60)
                h, m = divmod(m, 60)
                ttt = str(h) + "h" + str(m) + "m" + str(s) + "s"
                TEXT = "启动时间:" + ttt + "  CPU使用率:" + str(psutil.cpu_percent()) + "%"
                self.LAB_Title.config(text=TEXT)
                if (self.temperr < 5):
                    code, ref = PyUtil.ExecCommand("echo "+self.passwd+"|sudo -S bash sh/getcoretemp.sh")
                    if (code != 0):
                        self.Log_Error(ref)
                        raise Exception(ref) 
                    self.CPUCoreTemp = int(float(open("/tmp/psboxcpucoretemp", "r").readline().strip()))
                    if (self.MaxCPUCoreTemp < self.CPUCoreTemp):
                        self.MaxCPUCoreTemp = self.CPUCoreTemp
                    self.Btn_CPUTemp.config(text="CPU温度\n" + str(self.CPUCoreTemp) + " Max:" + str(self.MaxCPUCoreTemp))
                    if (self.CPUCoreTemp > self.cpuwarntemp):
                        self.Btn_CPUTemp.config(bg="red", fg='white')
                        self.Log_Error('CPU温度过高:' + str(self.CPUCoreTemp))
                    self.temperr = 0
            except :
                self.temperr=self.temperr+1
                self.Log_Error("温度读取错误:%d/5"%self.temperr)

    #摄像头测试

    def CarmeaTest(self):
        code, ref = PyUtil.ExecCommand('python3 cameratest.py')
        if (code != 0):
            self.BtnCameraTest.config(bg="red", fg='white')
            self.Log_Error('摄像头测试失败。' + ref)
        else:
            self.BtnCameraTest.config(bg="green", fg='white')
            self.Log_Info('摄像头测试通过')

    # 清除测试软件
    def Clear(self):
        os.system("bash sh/clear.sh")

    # 清除并关机
    def ClearAndShutdown(self):
        os.system("bash sh/clearandshutdown.sh")

    # 网络测试
    def startping(self):
        try:
            msg = MES.MesTest()
            self.BTN_Net.config(bg="green", fg='white')
            self.Log_Info(msg + "连接成功;服务器地址：" + MES.url)
        except:
            self.Log_Error("MES连接失败")
            self.BTN_Net.config(bg="red", fg='white')

    # 重置温度按钮
    def BtnCPUTempPress(self):
        self.Log_Error("重置温度检测数据")
        self.Btn_CPUTemp.config(bg="green", fg='white')
        self.temperr = 0
        self.MaxCPUCoreTemp = 0

    # USB测试
    def USBTest(self):
        code, ref = PyUtil.ExecCommand("bash sh/checkusb.sh")
        if (code == 0):
            self.BTN_USB.config(bg="green", fg='white')
            self.Log_Info(ref)
        else:
            self.BTN_USB.config(bg="red", fg='white')
            self.Log_Error(ref)

    # 激活信息
    def Active(self):
        code, ref = PyUtil.ExecCommand("echo "+self.passwd+"|sudo -S bash sh/checkactive.sh")
        if (code == 0):
            self.BTN_OSActive.config(bg="green", fg='white')
            self.Log_Info('系统激活校验通过\n'+ref)
        else:
            self.BTN_OSActive.config(bg="red", fg='white')
            self.Log_Error('系统激活校验失败\n'+ref)

    #smart测试
    def diskSmart(self):
        code, ref = PyUtil.ExecCommand("echo "+self.passwd+"|sudo -S bash sh/checksmart.sh")
        if (code == 0):
            self.BTN_diskinifo.config(bg="green", fg='white')
            self.Log_Info('Smart校验通过\n'+ref)
        else:
            self.BTN_diskinifo.config(bg="red", fg='white')
            self.Log_Error('Smart校验失败\n'+ref)

    # 配置检测
    def CheckInfo(self):
        code, info = PyUtil.ExecCommand("echo "+self.passwd+"|sudo -S bash sh/sysinfo.sh")
        if (code == 0):
            open('Current.info', 'w').write(info)
            code, ref = PyUtil.ExecCommand("diff Current.info First.info")
            if (code == 0):
                self.Log_Info("配置核对成功\n"+info)
                self.BTN_pzhd.config(bg="green", fg='white')
            else:
                self.Log_Error("配置核对失败。请检查异常\n" + ref)
                self.BTN_pzhd.config(bg="red", fg='white')
        else:
            self.Log_Error("配置核对失败。请检查异常\n" + info)
            self.BTN_pzhd.config(bg="red", fg='white')
        return

       

    # 制作首件
    def CreateFirst(self):
        code, ref = PyUtil.ExecCommand("echo "+self.passwd+"|sudo -S bash sh/sysinfo.sh")
        if (code == 0):
            self.Log_Info("首件信息创建完成\n" + ref);
            open('First.info', 'w').write(ref)
            self.BTN_pzhd.config(bg="green", fg='white')
        else:
            self.Log_Error("首件信息创建失败。请检查异常\n" + ref)
            self.BTN_pzhd.config(bg="red", fg='white')
        return


    # 播放声音
    def play(self):
        PyUtil.AudioPlay('sample.wav')
        ref = tkinter.messagebox.askquestion(title="提示", message="声音测试是否通过？")
        if (ref == 'yes'):
            self.AudioPlay.config(bg="green", fg='white')
        else:
            self.AudioPlay.config(bg="red", fg='white')

    # 录音
    def record(self):
        PyUtil.AudioRecord('record.wav')
        self.AudioListen.config(bg="green", fg='white')

    # 播放录音
    def playrecord(self):
        PyUtil.AudioPlay('record.wav')
        ref = tkinter.messagebox.askquestion(title="提示", message="录音测试是否通过？")
        if (ref == 'yes'):
            self.AudioRecordPlay.config(bg="green", fg='white')
        else:
            self.AudioRecordPlay.config(bg="red", fg='white')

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
            
    # 检查BIOS版本
    def CheckBiosVer(self):
        open('SN', 'w').write(self.TXT_SN.get("1.0", tkinter.END).strip())
        code, ref = PyUtil.ExecCommand("echo "+self.passwd+"|sudo -S bash sh/checkbiosver.sh")
        if (code == 0):
            self.BTN_CheckBiosVer.config(bg="green", fg='white')
            self.Log_Info(ref)
        else:
            self.BTN_CheckBiosVer.config(bg="red", fg='white')
            self.Log_Error(ref)
    
    # 上传测试日志
    def UpLoadTestLog(self):
        code, ref = PyUtil.ExecCommand("echo "+self.passwd+"|sudo -S bash sh/getcdkey.sh")
        CDK = io.open("/tmp/oscdkey").read()
        self.Log_Info("CDKEY:"+CDK)
        SN = self.TXT_SN.get("1.0", tkinter.END).strip()
        code, ref = PyUtil.ExecCommand("ip addr | grep link/ether | awk '{print $2}'")
        HWINFO = io.open("Current.info").read()+"\n"+ref
        code, ref = PyUtil.ExecCommand("echo "+self.passwd+"|sudo -S bash sh/checksmart.sh")
        HWHealth = self.LAB_Title.cget("text") + self.Btn_CPUTemp.cget("text")+"\n"+ref
        SoftInfo = "" + "\n测试员：" + self.TXT_User.get("1.0", tkinter.END).strip()
        try:
            if (MES.UploadTestLog(SN=SN, HWHealth=HWHealth, CDK=CDK, SoftInfo=SoftInfo, HWInfo=HWINFO)):
                self.Log_Info("测试日志上传成功")
                self.BTN_UploadTestLog.config(bg="green", fg='white')
                code, ref = PyUtil.ExecCommand("bash sh/uploadlog.sh "+SN)
                if (code == 0):
                    self.Log_Info("测试截图上传成功")
                else:
                    self.Log_Error("测试截图上传失败\n"+ref)
                return
            else:
                self.Log_Error("测试日志上传失败")
                self.BTN_UploadTestLog.config(bg="red", fg='white')
        except:
            self.Log_Error("测试日志上传失败")
            self.BTN_UploadTestLog.config(bg="red", fg='white')
            
            
    # DVD测试
    def DVDTest(self):
        code, ref = PyUtil.ExecCommand("bash sh/checkdvd.sh")
        if (code == 0):
            self.BTN_DvdTest.config(bg="green", fg='white')
            self.Log_Info(ref)
        else:
            self.BTN_DvdTest.config(bg="red", fg='white')
            self.Log_Error(ref)

    def Log_Error(self, logmsg):
        LogMsg = PyUtil.DatetimeNowStr() + "-[ERROR]:" + str(logmsg)
        self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'error')
        self.TXT_LOG.see("end")

    def Log_Info(self, logmsg):
        LogMsg = PyUtil.DatetimeNowStr() + "-[INFO]:" + str(logmsg)
        self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'info')
        self.TXT_LOG.see("end")

    def Log_Debug(self, logmsg):
        if (PyUtil.Config.Read("psbox", "debug") == '1'):
            LogMsg = PyUtil.DatetimeNowStr() + "-[DEBUG]:" + str(logmsg)
            self.TXT_LOG.insert(tkinter.END, LogMsg + "\n", 'debug')
            self.TXT_LOG.see("end")


MainForm()
