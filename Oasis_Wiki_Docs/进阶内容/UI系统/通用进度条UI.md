---
title: "通用进度条UI"
path_hash: "flWGOfyH"
category: "wiki"
breadcrumb: "进阶内容 / UI系统 / 通用进度条UI"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=flWGOfyH"
---

# 通用进度条UI
游戏中很多地方需要用到进度条，如角色技能蓄力、大招充能、道具耐久值等，编辑器提供了条形和环形两种样式的进度条供开发者选择，可以很方便的创建出来使用。
## 快速上手
### 1.创建进度条UI
进入[UI](#/api?h=C_l4e6Uq&anchor=ui)编辑器，选择元件
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/poqVsimage.png)
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/pi3cMimage.png)
从模板中创建条形或环形进度条
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/EBjn3image.png)

### 2.使用进度条UI
这里举例两种使用方式
#### 2.1创建到界面中
将创建好的进度条元件配置到界面中
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/hepCKimage.png)
打开```UGCPlayerController```的lua，游戏开始时进行调用
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/BRpfuimage.png)
```lua
local UGCPlayerController = {}

function UGCPlayerController:ReceiveBeginPlay()
    UGCPlayerController.SuperClass.ReceiveBeginPlay(self)
    self.Time = 10
    self.Duration = 0
    UGCWidgetManagerSystem.CreateWidgetAsync(UGCGameSystem.GetUGCResourcesFullPath('Asset/Blueprint/TestUI.TestUI_C'),
               function (Widget)
                   if Widget == nil then
                       print("UGCPlayerController:ReceiveBeginPlay(): Create failed")
                       return
                   end
                Widget:AddToViewPort()
                Widget.LineP:SetDuration(self.Time)
                Widget.CircleP:SetDuration(self.Time)

                UGCTimerUtility.CreateLuaTimer(0.1, function()
                    self.Duration = self.Duration + 0.1
                    KismetMathLibrary.FClamp(self.Duration, 0.0, 1.0)
                    if self.Duration / self.Time >= 1 then
                        UGCTimerUtility.RemoveLuaTimerByName("TestTimer")
                        return
                    end
                    Widget.LineP:SetText(self.Duration / self.Time)
                end, true, "TestTimer")
            end
           )
end

return UGCPlayerController
```
PIE即可看到实际效果
![企业微信截图_17794411892511.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/AdDgp%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_17794411892511.png)
#### 2.2在蓄力技能中使用
这里用蓄力技能进行举例，将进度条应用到技能的蓄力中使用
在技能蓄力阶段的创建进度条[UI](#/api?h=C_l4e6Uq&anchor=ui)任务，并点击它进行配置
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/iU90Wimage.png)
进度条[UI](#/api?h=C_l4e6Uq&anchor=ui)类型选择【自定义】，将创建好的进度条配置上，这里需要设置好锚点
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/X4kF2image.png)
PIE使用技能即可看到进度条效果
![2026-05-2211-40-58-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/mudOY2026-05-2211-40-58-ezgif.com-video-to-gif-converter.gif)
## 进度条渐变色功能
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/ebG2jimage.png)
条形进度条与环形进度条均支持进度条颜色渐变，配置项一样
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/oSLrgimage.png)
|配置项|说明|
|-|-|
|StartPoint|进度条渐变色起点设置。如图，渐变色起点进度为0.2且颜色为蓝色，则20%之前的进度条充能为蓝色|
|EndPoint|进度条渐变色终点设置。如图，渐变色终点进度为0.8颜色为紫色，则80%之后的进度条充能为紫色，中间20%到80%则为蓝色到紫色的渐变过渡|
|Percent|百分比设置，取值0~1|
|Color|颜色设置|
## 可使用接口
```lua
function TestProgressBarUI:SetDuration(duration)
	self.duration = duration
	self.along_duration = 0.0
	self.frequence = 0.05
	self:SetPercent(self.along_duration)

	UGCTimerUtility.CreateLuaTimer(self.frequence, function()
		self.along_duration = self.along_duration + self.frequence
		if self.along_duration > self.duration then
			UGCTimerUtility.RemoveLuaTimerByName("Duration_Timer")
			print("TestProgressBarUI:SetDuration(duration):ClearDuration_Timer")
		end
		self:SetPercent(self.along_duration / self.duration)
	end, true, "Duration_Timer")
end
```
传入进度条充满所需要的时间```duration```，进度条将会在经过该时间后充满（环形进度条和条形进度条的API调用方式一样）,如不需要随时间充满，则使用```SetPercent```即可

```
function TestProgressBarUI:SetText(text)
    self.TextBlock_0:SetText(text)
end
```
进度条数显设置，在需要显示进度的时候将[UI](#/api?h=C_l4e6Uq&anchor=ui)中的该组件的可见性设置为“可见”，调用即可修改数显（环形进度条数显随进度自动变化，可以不用设置）
