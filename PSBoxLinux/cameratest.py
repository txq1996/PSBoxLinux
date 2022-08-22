import cv2
import tkinter
import PIL.Image
import PIL.ImageTk

def Capture():
  cap = cv2.VideoCapture(0)
  if(cap.isOpened()==False):
    print("摄像头调用失败")
    exit(1)
  ret, frame = cap.read()
  frame = cv2.flip(frame, 1)
  cv2.imwrite("/tmp/capture.png", frame) # 保存路径
  cap.release()


Capture()

CameraForm = tkinter.Tk()
CameraForm.title("PSBox For Linux Camera Test")
CameraForm.resizable(False, False)
CameraForm.geometry('1208x850+50+50')
img = PIL.Image.open('/tmp/capture.png')
photo = PIL.ImageTk.PhotoImage(img)
image_Label = tkinter.Label(CameraForm,image=photo)
image_Label.grid(row=0, column=1)


def Exit0():
  exit(0)
def Exit1():
  exit(1)


def callback():
  return
 
CameraForm.protocol("WM_DELETE_WINDOW", callback)
CameraForm.BTNSUCCESS=tkinter.Button(CameraForm,text="Success",bg="whitesmoke",command=Exit0)
CameraForm.BTNSUCCESS.place(x=500,y=800,width=100,height=40)

CameraForm.BTNFAIL=tkinter.Button(CameraForm,text="Fail",bg="whitesmoke",command=Exit1)
CameraForm.BTNFAIL.place(x=650,y=800,width=100,height=40)

CameraForm.mainloop()
exit(0)