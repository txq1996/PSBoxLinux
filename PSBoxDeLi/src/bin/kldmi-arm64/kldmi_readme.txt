sudo ./kldmi + params

注：会默认从klutil.ini读取flash相关配置信息，请使用前修改klutil.ini

查看help信息
sudo ./kldmi + -h 


sudo ./kldmi --uuid=auto

注：params 可增加【 -c "flashchip" 】指定flash芯片型号，此参数只能是前两个参数，例：
sudo ./kldmi -c GD25Q256D + params

注：在windows下使用时需要先做下列操作
win10：
1、在window的搜索界面输入cmd，右键点击命令提示符，以管理员身份运行
2、输入bcdedit.exe /set TESTSIGNING ON
3、重启机器，后续即可正常使用工具
win7：
在开机的时候按下键盘的F8然后界面上点击禁用驱动程序签名强制，
这样进入系统后就不检测驱动程序签名。
这种方式不是永久性的，只是暂时，电脑重启后就失效了

然后以管理员身份运行命令提示符，在命令提示符内运行工具即可