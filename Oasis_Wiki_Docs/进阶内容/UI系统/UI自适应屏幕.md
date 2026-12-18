---
title: "UI自适应屏幕"
path_hash: "Bzoa9-Zi"
category: "wiki"
breadcrumb: "进阶内容 / UI系统 / UI自适应屏幕"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=Bzoa9-Zi"
---

# UI自适应屏幕

制作[UI](#/api?h=C_l4e6Uq&anchor=ui)界面时，如果想要保证[UI](#/api?h=C_l4e6Uq&anchor=ui)在不同分辨率的设备上以固定的比例正常显示，需要提前对[UI](#/api?h=C_l4e6Uq&anchor=ui)进行自适应适配，否则可能出现缩放比例不正确或者非预期的控件间隔现象。

![UI自适应效果图.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/k1xhMUI%E8%87%AA%E9%80%82%E5%BA%94%E6%95%88%E6%9E%9C%E5%9B%BE.gif)

<br>

## 设置层次结构

创建并进入【控件蓝图】界面（具体操作可参考 [UI系统快速入门](#/wiki?h=KgSe4MYW)），将屏幕分辨率设定为1920*1080（16：9）或点击 ``设计师 -> 屏幕尺寸`` 设定为“Apple iPhone 6+(Landscape)”。

![image.5.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/6JNVWimage.5.png)

右键 ``画布面板 -> 包裹 -> 尺寸框`` 在承载[UI](#/api?h=C_l4e6Uq&anchor=ui)界面的“画布面板”外包裹一层“尺寸框”。

![image.21.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/UMf5Kimage.21.png)

右键 ``尺寸框 -> 包裹 -> 缩放框`` 在“尺寸框”外包裹一层“缩放框”。

![image.22.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/xyCp7image.22.png)

右键 ``缩放框 -> 包裹 -> 画布面板`` 在“缩放框”外包裹一层“画布面板”。

![image.23.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/LZz6Pimage.23.png)

最终层次结构如图所示。

![image.18.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/N5boyimage.18.png)

<br>

## 相关参数设置

在 ``层次结构`` 中点击缩放框，在【详细信息】中将 ``锚点`` 更改为“四向拉伸”，并将“偏移左侧”、“偏移顶部”、“偏移右侧”和“偏移底部”数值均设置为0。

![image.24.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/LuMPqimage.24.png)

点击尺寸框，在【详细信息】中对尺寸框的尺寸进行设置，``宽度重载`` 设定为1920，``高度重载`` 设定为1080。

![image.33.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/Iepmhimage.33.png)

点击画布面板，在【详细信息】中将 ``水平对齐`` 设定为“水平对齐填充”，``垂直对齐`` 为“垂直居中填充”。

![image.27.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/lIILuimage.27.png)

---

### 居中型控件

若属于道具弹窗这类无需贴边的UI，调整尺寸框的 ``水平对齐`` 为水平对齐居中，``垂直对齐`` 为垂直居中对齐。

![image.31.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/vY1VPimage.31.png)
![image.29.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/2uIxRimage.29.png)

---

### 贴边型控件

若按钮有贴边需求，则调整尺寸框的 ``水平对齐`` 为水平右对齐，``垂直对齐`` 为垂直居中对齐。

![ScreenShot_2025-12-22_155524_627.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/S8tGpScreenShot_2025-12-22_155524_627.png)
![image.28.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/8znyIimage.28.png)

<br>

## 实现UI界面

完成以上层级结构设置后，开发者根据自身需要添加[UI](#/api?h=C_l4e6Uq&anchor=ui)控件元素，该控件蓝图即带有自适应缩放效果。

![image.20.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/ozmovimage.20.png)
