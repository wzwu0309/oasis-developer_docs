---
title: "编辑器Debug调试"
path_hash: "Er6BqPSe"
category: "wiki"
breadcrumb: "绿洲编辑器基础内容 / 调试游戏 / 编辑器Debug调试"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=Er6BqPSe"
---

# 编辑器Debug调试

当你在绿洲启元编辑器启动开发时，需要经常调试玩法来验证功能，下面会逐步介绍如何在编辑器内调试你的游戏。

<br>

## 流程

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/1d0Plimage.png)

<br>

## 实战演练

1. 登录绿洲启元编辑器之后，我们选择 【2.5D游戏】 模板创建工程

![ShadowTrackerExtraUGCEditor.exe_20261104_151839.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/rBQjcShadowTrackerExtraUGCEditor.exe_20261104_151839.png)

2. 点击【调试】,等待服务器启动

![局部截取_20261104_164039.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/eAWv2%E5%B1%80%E9%83%A8%E6%88%AA%E5%8F%96_20261104_164039.png)

3. 等待服务器与客户端启动

![ShadowTrackerExtraUGCEditor.exe_20261104_155707.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/2wS5nShadowTrackerExtraUGCEditor.exe_20261104_155707.png)

4. 进入游戏，开始调试你的游戏吧

![ShadowTrackerExtraUGCEditor.exe_20261104_155703.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/hd3KSShadowTrackerExtraUGCEditor.exe_20261104_155703.png)

<br>

## 常见问题

#### 1. 调试的日志位置在哪里?

这要看你的绿洲启元编辑器安装在哪里，你的项目名字是什么。

举例来说，我的绿洲启元编辑器安装在 D:\UGCEditor，项目名字是Basic_DEBUG，那么我的日志就在：
D:\UGCEditor\WindowsUGCEditor\ShadowTrackerExtra\Saved\Logs\Basic_DEBUG目录下的两个文件夹Clientlog 和 DSlog中，分别为客户端日志和服务器日志：

![gui15.67df5aac.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/gui15.67df5aac.png)
<br>

#### 2. 出现了服务器超时的提示怎么办？

有时候会出现如下图的情况，属于网络波动的正常情况，请等待一会就好了：

![gui16.0b1bffb5.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/gui16.0b1bffb5.png)
<br>

#### 3. 服务器什么时候启动完毕？

服务器成功启动会有对应的提示，如果出现 DS Failed 的日志提示，请根据日志提示修复工程后再次尝试调试

![gui17.91d503b4.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/gui17.91d503b4.png)
