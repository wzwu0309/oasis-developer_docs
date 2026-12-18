---
title: "模式配置（单人PVE模式）"
path_hash: "wgzl7Xbo"
category: "wiki"
breadcrumb: "玩法案例及模板 / 多人PVE模板 / 模式配置（单人PVE模式）"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=wgzl7Xbo"
---

# 模式配置（单人PVE模式）

目前的单人PVE模式下，单次匹配进入模式后，玩家可以逐个挑战解锁下一副本，直至结算；

同时也支持同一模式不同难度的配置和解锁

模式配置分为两大块内容：

- 该模式战斗内容的配置（包括副本，怪物，刷新道具，关底商店）,对应配置表格：Asset\Data\Table\UGCGameModeConfig.uasset
- 该模式在大厅的显示配置（显示名称，图片说明等）,对应配置表格：Asset\Data\Table\UGCGameModeDetail.uasset

<br>

## UGCGameModeConfig

这个表格是一个模式下战斗内容的汇总表，也是一个模式衔接各个模块的中枢表格。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/YjQ32image.png)

参数说明：

- ModeId：模式表的唯一ID,从二次大厅选择的每个玩法模式和难度，就对应这里唯一的模式ID
- ModeName：供有需要读取关卡名称的地方读取显示
- Difficulty：难度信息读取
- LevelCount：这一模式总共包含的小副本数量，纯查看用
- UnlockDesc：模式解锁条件信息读取处

> 初始解锁关卡需在UGCPlayerState.lua文件下，修改PlayerData.GameCompletionRecord = PlayerData.GameCompletionRecord or下的Modeid，则可设定初始解锁关卡。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/kICt1image.png)

- UnlockMode：通关该模式后对应可解锁的模式ID
- EnemyRefresh：刷怪方案表的ID，读取：Asset\Data\Table\DT_MonsterSpawnScheme.uasset 中的ID
- ItemRefresh：道具刷新方案表的ID，读取：Asset\Data\Table\DT_ItemSpawnScheme.uasset中的ID
- ShopAfterLevel：每个副本关底解锁的局内商店刷新方案，依次是从第一关到最后一关，ID读取的是Asset\Data\Table\UGCDropGroup.uasset中的ID
- TrapRefresh：机关方案表的ID（目前没做这方面的功能设计，未接入lua）
- SettlementExpCount：通过每一副本后获取的经验数量
- SettlementTalentCount：通过每一副本后获取的天赋点数量
- GameModeActorMgr： 模式管理器路径，通过模式管理器可管理模式内的副本通关分数，游戏总时长，结算规则，副本关卡资源及其刷新数量、顺序等几乎全部战斗内所需的逻辑配置
- FreeReviveCount：当前模式战斗内免费复活总次数
- PaidReviveCount：当前模式战斗内付费复活总次数
- Price：
  - 0：复活使用的货币物品ID，读取：Asset\Data\Table\UGCObject.uasset中的ID
  - 1: 单次复活消耗的货币数量

<br>

## UGCGameModeDetail

模式图片表是一个模式在大厅的各个显示内容的配置，是大厅里展示模式信息所需的关键表。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/PqczAimage.png)

参数说明：

- ID：模式图片表的唯一ID,从二次大厅看到的每个玩法模式，就对应这里唯一的模式ID
- ModeName：供大厅读取关卡名称的地方读取显示
- ModeDesc：模式描述信息读取处
- ModeBanner：二次大厅主页展示区域，当前模式小图读取处
- ModePost：模式选择界面，当前模式大图读取处
- ModeIDs：在这个模式展示图占位下，不同难度对应的模式ID，读取：Asset\Data\Table\UGCGameModeConfig.uasset中的ID，难度依次为：简单、困难、梦魇
- Hide ：是否隐藏本模式显示，勾选即隐藏

<br>

## 工程设置

单人闯关模式工程设置，UGCGameModeConfig表中新增模式ModeID需要在工程设置中的多模式配置处同步配置。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/HDGz2image.png)

在多模式配置数组中添加元素，模式ID对应UGCGameModeConfig.uasset中的ModeID，如”单人闯关简单难度”ModeID为1002，此处模式ID应为1002.添加模式后，其他配置保持默认即可。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/hqFGPimage.png)

> 新增多人模式配置略有区别，详情见模式配置（多人PVE模式）表

调试时修改PlayNum为1，启动单人闯关调试。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/6ISKximage.png)
