import tkinter
import PIL.Image
import PIL.ImageTk
import subprocess
import os

class MainForm():
    def __init__(self):
        self.photo=None
        self.image_Label=None
        self.Form = tkinter.Tk()
        self.Form.title("PSBox For Linux 摄像头测试")
        self.Form.resizable(False, False)
        self.Form.geometry('1208x850+50+50')
        #屏蔽关闭按钮
        self.Form.protocol("WM_DELETE_WINDOW", self.callback)

        self.Form.BTNSUCCESS=tkinter.Button(self.Form,text="重试",bg="whitesmoke",command=self.Capture)
        self.Form.BTNSUCCESS.place(x=400,y=800,width=100,height=40)

        self.Form.BTNSUCCESS=tkinter.Button(self.Form,text="通过",bg="whitesmoke",command=self.Exit0)
        self.Form.BTNSUCCESS.place(x=550,y=800,width=100,height=40)

        self.Form.BTNFAIL=tkinter.Button(self.Form,text="失败",bg="whitesmoke",command=self.Exit1)
        self.Form.BTNFAIL.place(x=700,y=800,width=100,height=40)

        self.Capture()
        self.Form.mainloop()

    def Exit0(self):
      exit(0)
    def Exit1(self):
      exit(1)
    def callback(self):
      return

    def Capture(self):
      code, ref = subprocess.getstatusoutput("cd /tmp/ && mplayer -vo png -frames 1 tv://")
      if (code != 0):
        print(ref)
        exit(code)
      else:
        if (not os.path.exists("/tmp/00000001.png")):
            print("拍照失败")
            exit(1)
        img = PIL.Image.open('/tmp/00000001.png')
        self.photo = PIL.ImageTk.PhotoImage(img)
        self.image_Label = tkinter.Label(self.Form,image=self.photo)  
        self.image_Label.grid(row=0, column=1)

MainForm()
