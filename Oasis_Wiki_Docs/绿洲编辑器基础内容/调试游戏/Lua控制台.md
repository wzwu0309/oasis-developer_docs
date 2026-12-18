---
title: "Lua控制台"
path_hash: "2qoH_sy9"
category: "wiki"
breadcrumb: "绿洲编辑器基础内容 / 调试游戏 / Lua控制台"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=2qoH_sy9"
---

# Lua控制台

## 使用方法：

1.启动PIE

<br>

2.打开Lua控制台

<br>

![企业微信截图_16868355082730.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868355082730.png)

<br>

3.在控制台中输入connect指令，连接ds或者客户端

<br>

![企业微信截图_16868355201180.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868355201180.png)

<br>

4.使用指令对ds或者client进行调试（使用help指令查看所有指令）：

<br>

![企业微信截图_16868355371031.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868355371031.png)

<br>

5.进入交互模式实时运行lua语句：

<br>

![企业微信截图_16868355446708.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868355446708.png)

<br>

## 热更新指令

在Lua控制台中，支持实时更新lua脚本,更多详细说明，请参考help指令：

<br>

### 用法：

目前支持以下两种用法：

<br>

1.蓝图lua事件函数：

<br>

![企业微信截图_16868355563411.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868355563411.png)

<br>

2.使用require加载的lua module：

<br>

![企业微信截图_16868355698382.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868355698382.png)

<br>

如上图，热更新lua module A的时候，UGCGameMode中的 local A 也会跟着更新

<br>

注，暂不支持绑定的热更新(因为蓝图函数无法执行重载)：

<br>

![企业微信截图_1686835640104.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_1686835640104.png)

<br>

如上图，热更新的时候，Box绑定的OnComponentBeginOverlap并不会自动更新

<br>

如果希望绑定也可以热更新，可以参考下图方法：

<br>

![企业微信截图_16868356516308.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868356516308.png)

<br>

在绑定函数中放一个Lua函数(LuaInnerFunction)，可以热更新这个Lua函数（LuaInnerFunction）

<br>

### 回调：

<br>

热更新前会触发module的一个回调：

<br>

![企业微信截图_16868356632314.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868356632314.png)

<br>

如上图，热更新lua module A的时候，会触发回调函数OnHotReload(self)

<br>

注，对于Actor的回调函数，会每个Actor触发一次：

<br>

![企业微信截图_16868356735597.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_16868356735597.png)

<br>

如上图，热更新Script.Blueprint.Cube_Blueprint 的时候，在场景中的两个Actor，都会触发一次回调函数OnHotReload(self)。

<br>

## 自动补全

<br>

1.可以Tab 对单词进行自动补全，并在候选词之间切换

<br>

2.可以使用list指令列出所有自动补全候选词

<br>

3.自动补全在交互模式下生效
