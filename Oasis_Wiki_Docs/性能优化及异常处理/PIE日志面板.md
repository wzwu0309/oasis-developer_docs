---
title: "PIE日志面板"
path_hash: "RFFDnLNY"
category: "wiki"
breadcrumb: "性能优化及异常处理 / PIE日志面板"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=RFFDnLNY"
---

# PIE日志面板

## PIE日志面板

PIE日志面板是围绕当前UGC工程的当前PIE会话，提供快速查看Client/DS日志、支持实时追尾、分类过滤、关键字检索和Lua文件跳转的开发工具。

<br>

## 功能概述

相较于直接去日志目录翻文件，已经原本的日志面板，PIE日志面板更适合以下场景：

- **PIE过程中实时观察输出**：不需要手动反复打开日志文件，对于服务端的日志，不需要关闭PIE后等待下载。
- **快速区分客户端与服务器**：左侧直接拆分当前会话日志文件。
- **聚焦业务日志**：可按User Log、Lua Log、Error Log过滤。
- **快速定位Lua报错**：日志里带有 Script /* .lua:行号 时可直接跳转到指定lua文件。

<br>

## 功能详解

### 前置依赖

无前置依赖条件。PIE日志面板作为编辑器页签形式提供，通常从开发工具相关入口打开 Log Viewer 页签即可。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/gQSqGimage.png)

### 整体简介

### 数据范围

日志面板关注以下数据范围：

- **当前UGC工程**的日志目录。
- **当前PIE会话**期间生成的日志文件。
- 日志来源为：
    Clientlog/FullLog
    DSlog/FullLog
如果当前还没有启动PIE，或者本次PIE尚未产生日志文件，则左侧列表为空，开发者需要启动调试耐心等待日志出现。

![image.2.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/Mvwdyimage.2.png)

### 界面组成

![image.3.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/4IkLLimage.3.png)

### 详细说明

### 左侧区域：当前会话日志文件列表

![image.9.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/cjb7simage.9.png)

左侧列表用于展示当前 PIE 会话内识别到的日志文件，主要特点如下：

- **按类型展示**：优先展示 Client ，其后展示 DS 。
- **按编号命名**：同一会话下的文件会显示为 Client 1、Client 2、DS 1、DS 2 等。
- **切换即切文件**：点击左侧项后，右侧立即切换到对应日志内容。
- **会自动跟踪新文件**：如果 PIE 过程中新增了新的Client/DS日志文件，面板会自动刷新左侧列表。

### 右侧顶部：搜索与过滤区

![image.8.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/oB2mDimage.8.png)

顶部区域由 “关键字搜索 + 匹配选项 + 日志分类过滤” 组成。

#### 关键字搜索

搜索框用于**在当前选中的单个日志文件内**进行实时过滤，输入后立即生效。
搜索规则：

- **默认行为**：子串匹配。
- **默认大小写**：不区分大小写。
- **匹配范围**：仅当前右侧已加载的当前文件日志，不会跨左侧多个文件联查。
- **高亮显示**：命中的关键字会在日志内容中高亮。

Aa：大小写匹配
勾选Aa后，搜索将改为**区分大小写**。
示例：

- 搜索 client 且勾选 Aa 时，Client 不会命中。
- 搜索 Client 且勾选 Aa 时，只会命中大小写完全一致的内容。

W：整词匹配
勾选 W 后，搜索将按**完整单词边界**匹配，而不是普通子串匹配。

适用场景：

- 想搜 client，但不希望命中更长字符串中的一部分。
- 想缩小命中范围，降低噪音。

### 日志级别过滤

![image.7.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/MMTu4image.7.png)

过滤下拉框支持多选，当前提供以下几个选项：

- User Log：业务主动打印的用户日志，也就是调用 ugcprint 为前缀的接口打印出来的日志信息，开发者一般关注此类信息。
ugcprint
ugcprint_withlevel
ugctagprint
ugcprint_format
ugcprint_concat
- Lua Log：普通 Lua 运行日志，也就是内核 Lua 日志，有部分关键信息在此。
- Error Log：Lua 异常或报错日志，重点用于定位 [LuaException]。
- All：显示所有类别，包括未被上述三类命中的其他日志。

#### 需要特别说明的语义：

- Lua Log 不是 All：它只代表 Lua 普通日志，不包含 User Log 和 Error Log。
- **全部不勾选时，结果为空**：这是刻意设计，表示当前不显示任何日志。
- **搜索与过滤可叠加**：先按类别过滤，再在过滤结果上搜索。

### 日志列表区

![image.6.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/bJ9yVimage.6.png)

右侧主区域按列展示日志内容，包含：

- **Time**：从原始日志头提取出的时间，便于快速对时。
- **Level**：当前行的分类结果，如 UserLog、LuaLog、LuaError、Other。
- **Content**：日志正文，支持多行显示与搜索高亮。
- **File**：当日志中解析到 Lua 文件定位信息时，这一列会显示可点击的文件链接。

**颜色语义：**

- **绿色**：User Log
- **蓝色**：Lua Log
- **红色**：Error Log
- **白色**：其他日志

### 实时追尾能力

日志面板支持近实时追尾，适合在PIE过程中持续观察输出。

#### 行为特点：

- 面板会定时检查当前文件是否有新增内容。
- 如果当前文件正在被外部进程持续写入，面板会把新增行增量追加到列表中。
- 如果日志中的一条信息跨多行输出，面板会尽量把续行合并到上一条逻辑日志中，便于阅读异常堆栈。
- 当 PIE 会话产生新文件时，左侧列表会自动更新。

#### 推荐使用方式：

- 保持面板打开。
- 左侧固定在目标 Client 或 DS 文件上。
- 结合搜索词实时观察新增输出。

### Lua文件跳转

![image.5.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/hz6zPimage.5.png)

当某条日志里带有类似 Script/xxx.lua:123 的位置信息时，右侧 File 列会显示一个可点击链接，例如 UGCGameMode.lua:123。

#### 点击后行为：

- 会优先尝试通过源码访问器在 IDE 中**直接打开到对应行号**。
- 如果 IDE 跳转不可用，则回退为使用系统默认方式打开对应文件。

#### 适用范围：

- 主要面向 **UGC 工程自身的** Script/ 目录。
- 不用于核心引擎侧或其他不在当前 UGC 工程脚本目录内的 Lua 文件。

### 右键菜单

![image.4.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/3W3ARimage.4.png)

在日志列表中右键，可使用以下功能：

Clear (Keep only new logs)

这个操作的含义是：**从当前时刻开始，只保留之后新到达的日志**。

需要注意：

- 它**不会删除磁盘文件。**
- 它**不会真正清空日志源。**
- 它本质上是把当前显示起点前移，用于让你聚焦后续新增输出。
- 切换文件时，这个“清空起点”会按文件分别记忆。

**典型场景：**

- 点击某个按钮前先执行一次 Clear。
- 然后只观察这次操作之后新增的日志，便于排查单次流程。

Open Log Folder

用于打开当前工程对应的日志目录，便于进一步手动查看原始日志文件

<br>

## 功能使用

### 样例

### 场景一：看当前PIE的Client/DS输出

1.启动PIE。
2.打开UGC Log Viewer。
3.在左侧选择目标 Client 或 DS。
4.观察右侧实时追加的日志内容。

### 场景二：只看Lua报错

1.打开过滤下拉框。
2.仅勾选 Error Log.
3.如有需要，在搜索框继续输入函数名、模块名或错误关键字。

### 场景三：只观察一次操作之后的新日志

1.在执行目标操作前右键选择 Clear (Keep only new logs)。
2.回到编辑器执行操作。
3.只观察后续新增日志，避免被历史内容干扰。

### 场景四：根据日志直接跳脚本

1.在右侧定位到带 lua:行号 的报错。
2.点击 File 列中的链接。
3.直接跳到对应脚本位置继续排查。

### 状态记忆说明

面板会尽量记住一些使用状态，以减少反复操作：

- **上次选中的日志文件。**
- **某个文件上一次** Clear 的起点。

但在新的 PIE 会话开始后，面板会将上次PIE显示的日志清除掉，只显示当前PIE的客户端和服务端的日志。

<br>

## 使用注意事项

- **左侧文件列表只看当前会话**：如果你想找更久以前的历史日志，请直接到日志目录，使用第三方文本编辑器（推荐VSCode）手动查看。
- **搜索只针对当前选中文件**：它不是跨文件全局搜索。
- All 与单项过滤语义不同：All 是显示全部，Lua Log 只是其中一个子类。
- **全部过滤项不勾选时不显示任何内容**：这是为了让过滤行为更直观、可控。
- Clear 只是视图级行为：不会影响原始日志文件。

<br>

## 常见问题

### 为什么打开面板后左侧没有文件？

常见原因有：

- 当前还没启动 PIE。
- 当前 PIE 还没产生新的 Clientlog/DSlog 文件。
- 当前工程名未正确识别，导致面板无法定位到对应日志目录，一般重新切换工程或者重启编辑器就可以解决此问题。

### 为什么只看到 Client 1 / DS 1？

面板按当前 PIE 会话真实生成的日志文件展示。如果本次只启动了一个客户端和一个 DS，那么左侧只显示一份对应日志是正常的。

### 为什么某些日志没有出现在 User Log / Lua Log / Error Log 里？

这类日志通常会被归入 **Other**。如果需要查看它们，请直接勾选 All。
