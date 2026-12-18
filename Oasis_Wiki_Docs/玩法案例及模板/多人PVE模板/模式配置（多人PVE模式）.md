---
title: "模式配置（多人PVE模式）"
path_hash: "2we5xBj5"
category: "wiki"
breadcrumb: "玩法案例及模板 / 多人PVE模板 / 模式配置（多人PVE模式）"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=2we5xBj5"
---

# 模式配置（多人PVE模式）

## 队伍关系的的建立改变

### 队伍关系建立流程

玩家需先在和平大厅组队进入枪火大厅完成队伍关系的建立。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/hQIRDimage.png)

1. 进入枪火大厅后可进行模式/难度/是否自动匹配队友的选择。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/cJjSZimage.png)

2. 需队友完成准备后，队长才可开始游戏，每次切换模式将自动重置准备状态。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/xJ0JVimage.png)

3. 若勾选自动匹配队友，则会补充对应模式人数的队友进入战斗DS（阶段匹配功能生效除外），新增队友为临时队友，不加入枪火大厅的队伍关系。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/7A4w3image.png)

4. 对局结束后返回枪火大厅，仍保留原和平大厅队伍关系。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/NWVOkimage.png)

<br>

### 队伍关系规则

- 枪火多人模式的队伍关系继承于和平大厅，通过读取和平大厅的人数来确定枪火大厅的人数
- 枪火大厅内的队伍大厅关系不可改变，不允许进行离队，转让队长等操作
- 若玩家从枪火大厅退出，则提示有玩家从枪火大厅退出，需返回和平大厅重新进行匹配才可开始游戏，退出的玩家需退出队伍才可进行其他游戏，显示未退出队伍玩家状态为游戏中
- 退出玩家位于和平大厅中进行转让队长/退出队伍等队伍操作，此时队伍状态不同步到枪火大厅中，直到所有玩家退出枪火大厅再次进行本模式的匹配
- 玩家开启”自动匹配队友“功能时，进入战斗DS会自动匹配相应队友，本队伍关系仅存在战斗DS中，完成结算后依旧保留原和平大厅队伍
- 若玩家在游玩过程中强行退出，则在结算后在枪火大厅显示该玩家掉线，需重新退出至和平大厅重新匹配

<br>

## 多人模式的模式配置

枪火多人PVE模式配置与枪火单人PVE模式配置相似，玩家可在配表文件与Lua文件进行修改，以完成所需模式的配置。

同时也支持同一模式不同难度的配置和解锁。

模式配置分为两大块内容：

- 战斗内容的配置（包括副本，怪物，刷新道具，关底商店，解锁关卡，模式人数）,对应配置表格：Asset\Data\Table\UGCGameModeConfig.uasset
- 该模式在大厅的显示配置（显示名称，图片说明等）,对应配置表格：Asset\Data\Table\UGCGameModeDetail.uasset

### 战斗内容的配置

#### UGCGameModeConfig

这个表格是一个模式下战斗内容的汇总表，也是一个模式衔接各个模块的中枢表格。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/2LG3Iimage.png)

参数说明：

- ModeId：模式表的唯一ID,从二次大厅选择的每个玩法模式和难度，就对应这里唯一的模式ID
- ModeName：供有需要读取关卡名称的地方读取显示
- Difficulty：难度信息读取
- LevelCount：这一模式总共包含的小副本数量，纯查看用
- UnlockDesc：模式解锁条件信息读取处
- UnlockMode：通关该模式后对应可解锁的模式ID
- EnemyRefresh：刷怪方案表的ID，读取：Asset\Data\Table\DT_MonsterSpawnScheme.uasset中的ID
- ItemRefresh：道具刷新方案表的ID，读取：Asset\Data\Table\DT_ItemSpawnScheme.uasset中的ID
- ShopAfterLevel：每个副本关底解锁的局内商店刷新方案，依次是从第一关到最后一关，ID读取的是Asset\Data\Table\UGCDropGroup.uasset中的ID
- TrapRefresh：机关方案表的ID
- SettlementExpCount：通过每一副本后获取的经验数量
- （暂未生效）SettlementTalentCount：通过每一副本后获取的天赋点数量
- GameModeActorMgr： 模式管理器路径，通过模式管理器可管理模式内的副本通关分数，游戏总时长，结算规则，副本关卡资源及其刷新数量、顺序等几乎全部战斗内所需的逻辑配置
- FreeReviveCount：当前模式战斗内免费复活总次数
- PaidReviveCount：当前模式战斗内付费复活总次数
- Price：
  - 0：复活使用的货币物品ID，读取：Asset\Data\Table\UGCObject.uasset中的ID
  - 1: 单次复活消耗的货币数量

---

#### 工程设置

1. 多人模式需在工程设置中调整所需人数，才可进行多人模式的适配。

以“多人闯关（四人）简单”示例，打开工程设置-UGC项目-Multi-mode Game

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/RhpGnimage.png)

在多模式配置中在数组中添加元素，模式ID对应UGCGameModeConfig.uasset中的ModeID，如”多人闯关（四人）简单”ModeID为1008，此处模式ID应为1008.

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/Rpjw5image.png)

打开元素下MatchSetting，以”多人闯关（四人）简单”举例，队伍数量为1，小队玩家数量为4，其他建议依照默认。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/hFvbKimage.png)

2. 多人模式若需在PIE（编辑器）进行调试，需在调试面板中，选择子模式调试，输入大厅ModeID（1001），并在队伍玩家的数组中选择对应的小队人数再进行调试。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/u0KRkimage.png)

---

#### 模式解锁设置

1. 解锁目标关卡功能位于UGCGameModeConfig.uasset中的UnlockDesc词条，在关卡下填写需解锁目标关卡的ModeID，完成此关卡便可以解锁目标关卡。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/9HRUiimage.png)

2. 初始解锁关卡需在UGCPlayerState.lua文件下，修改PlayerData.GameCompletionRecord = PlayerData.GameCompletionRecord or下的Modeid，则可设定初始解锁关卡

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/sqpoYimage.png)

<br>

### 大厅的显示配置

#### UGCGameModeDetail

添加新增关卡在大厅的显示的重要配置文件，是大厅里展示模式信息所需的关键表。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/5FEx7image.png)

参数说明：

- ID：模式图片表的唯一ID,从二次大厅看到的每个玩法模式，就对应这里唯一的模式ID
- ModeName：供大厅读取关卡名称的地方读取显示
- ModeDesc：模式描述信息读取处
- ModeBanner：二次大厅主页展示区域，当前模式小图读取处
- ModePost：模式选择界面，当前模式大图读取处
- ModeIDs：在这个模式展示图占位下，不同难度对应的模式ID，读取：Asset\Data\Table\UGCGameModeConfig.uasset中的ID，根据输入顺序决定战火大厅的关卡难度选择的顺序
- Hide：是否隐藏本模式显示，勾选即隐藏
