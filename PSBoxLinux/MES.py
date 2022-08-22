import os
import requests
import json
import PyUtil
import operator

url = "192.168.110.3:9000"
def MesTOKEN():
    return {
        'Authorization':'Bearer 00ec1394-3182-4f93-a482-9600d523a0f4',
        'Content-Type':'application/json'
    }
    res = requests.get("http://"+url+"/oauthserver/oauth/token?username=username&password=password.&client_id=MIClient&client_secret=secret&grant_type=password")
    if(res.ok):
        print(res.json()["access_token"])
        return {
            'Authorization':'Bearer '+res.json()["access_token"]+'',
            'Content-Type':'application/json'
        }



def MesTest():
    res = requests.get("http://"+url+"/static/MES/static/privateInfo/index.json",timeout=1)
    if(res.ok):
        return res.json()["login"]["system_title"]
def MESGetMO(SN):
    res =requests.get("http://"+url+"/blazerproduction/test/sn/info/"+SN,headers=MesTOKEN(),timeout=1)
    if(res.ok):
        return res.json()["mo"]


def UploadTestLog(HWHealth,HWInfo,CDK,SN,SoftInfo):
    TestLog={
         "sn":SN,
         "testTime":PyUtil.DatetimeNowStr(),
         "mo":MESGetMO(SN=SN),
         "hardwareHealthStatus":HWHealth,
         "hardwareInformation":HWInfo,
         "secretKey":CDK,
         "sn":SN,
         "softwareInformation":SoftInfo
        }
    print(TestLog)
    res=requests.post("http://"+url+"/blazerproduction/test/log",data=json.dumps(TestLog),headers=MesTOKEN(),timeout=3)
    if(res.content.decode().__contains__("true")):
        print('TestLog Upload Success')
        return True
    else:
        print('TestLog Upload Fail')
        print(res.content)
        return False



