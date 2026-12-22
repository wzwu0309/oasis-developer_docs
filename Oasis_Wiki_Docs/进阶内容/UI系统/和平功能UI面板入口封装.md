---
title: "和平功能UI面板入口封装"
path_hash: "6WLHphVF"
category: "wiki"
breadcrumb: "进阶内容 / UI系统 / 和平功能UI面板入口封装"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=6WLHphVF"
---

# 和平功能UI面板入口封装

## 冲刺按钮

### 查询自动冲刺状态

`UGCPlayerPawnSystem.IsAutoSprintEnabled`

```lua
---获取是否处于自动冲刺状态
---生效范围：客户端
---@param PlayerPawn PlayerPawn @玩家角色
---@return boolean @是否处于自动冲刺状态
function UGCPlayerPawnSystem.IsAutoSprintEnabled(PlayerPawn)
```

查询本地玩家是否开启了自动冲刺模式，PlayerPawn 无效时返回 false。

```lua
local Pawn = UGCGameSystem.GetLocalPlayerPawn()
local bEnabled = UGCPlayerPawnSystem.IsAutoSprintEnabled(Pawn)
```

---

### 冲刺状态说明

进入/退出自动冲刺使用已有接口 UGCPlayerPawnSystem.SwitchPoseState(PlayerPawn, PoseState)：
传入冲刺姿态（ESTEPoseState.Sprint / SwimSprint / CrouchSprint / Crawl）即进入自动冲刺模式。
传入非冲刺姿态（Stand / Crouch / Prone / Swim 等）即退出。

```lua
local Pawn = UGCGameSystem.GetLocalPlayerPawn()
UGCPlayerPawnSystem.SwitchPoseState(Pawn, ESTEPoseState.Sprint)  -- 进入
UGCPlayerPawnSystem.SwitchPoseState(Pawn, ESTEPoseState.Stand)   -- 退出
```

> IsAutoSprintEnabled 查询的是"自动冲刺模式是否开启"，与"角色当前是否在冲刺动作"是两个概念。如需判断任意角色当前是否处于冲刺动作（服务器&客户端均可用），使用已有接口 UGCPlayerPawnSystem.HasPawnState(Pawn, EPawnState.Sprint)。

---

### 案例演示

在button中绑定对应代码，即可实现自动切换冲刺状态按钮，参考代码如下。

```lua
function button:Button_267_OnClicked()
    local Pawn = UGCGameSystem.GetLocalPlayerPawn()
    if not UE.IsValid(Pawn) then
        print("Pawn无效")
        return
    end

    -- 切换自动冲刺状态
    self.bAutoSprint = not self.bAutoSprint

    if self.bAutoSprint then
        UGCPlayerPawnSystem.SwitchPoseState(Pawn, ESTEPoseState.Sprint)
        print("自动冲刺已开启")
    else
        UGCPlayerPawnSystem.SwitchPoseState(Pawn, ESTEPoseState.Stand)
        print("自动冲刺已关闭")
    end
	return nil;
end
```

![QQ录屏20261214145821 (1).gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/pfCQXQQ%E5%BD%95%E5%B1%8F20261214145821%20(1).gif)

<br>

## 万能标点按钮

`UGCPlayerControllerSystem.MakeQuickMark`

```lua
---在准星处进行快速标点
---生效范围：客户端
---@param PlayerController PlayerController @玩家控制器
---@return boolean @是否成功触发标点
function UGCPlayerControllerSystem.MakeQuickMark(PlayerController)
```

效果与点击原生万能标点按钮一致：在当前准星指向的位置落一个标记。仅对本地玩家有效。

```lua
local PC = UGCGameSystem.GetLocalPlayerController()
local bTriggered = UGCPlayerControllerSystem.MakeQuickMark(PC)
```

返回 true 表示标点动作已触发。

---

### 案例演示

在button中绑定对应代码，即可实现万能标点按钮，参考代码如下。

```lua
function button:Button_367_OnClicked()
	local PC = UGCGameSystem.GetLocalPlayerController()
	local bTriggered = UGCPlayerControllerSystem.MakeQuickMark(PC)
end
```

![QQ录屏20261214152324.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/ZgvZuQQ%E5%BD%95%E5%B1%8F20261214152324.gif)

<br>

## 战斗聊天

战斗聊天面板是和平 HUD 原生的快捷消息/聊天历史面板（快捷消息、聊天历史、3D 表情、好友、观战、文字输入）。

> 注意与仿大厅聊天区分： UGCWidgetManagerSystem.LoadLobbyChatFrameUI() 打开的是仿大厅聊天窗。

---

### 战斗聊天框

**打开战斗聊天框**
`UGCWidgetManagerSystem.OpenBattleChatBox`

```lua
---打开战斗聊天框
---生效范围：客户端
---@param ScreenPosition FVector2D @可选，面板目标位置
---@param Alignment FVector2D @可选，面板自身对齐点
function UGCWidgetManagerSystem.OpenBattleChatBox(ScreenPosition, Alignment)
```

| 参数| 含义| 取值|
| ---------------- | ---------------- | ----------------------------------------------- |
| `ScreenPosition` | 屏幕目标位置           | 归一化 0\~1，(0,0)=屏幕左上角，(0.5,0.5)=屏幕中心，(1,1)=屏幕右下角 |
| `Alignment`      | 面板自身对齐点，默认 (0,0) | 归一化 0\~1，(0,0)=面板左上角，(0.5,0.5)=面板中心，(1,1)=面板右下角 |

- 不传参数：在默认位置打开面板（若之前设置过位置，则恢复默认位置）；
- 传参数：按指定位置打开，位置持续生效，后续打开保持最近一次设置的位置。

```lua
UGCWidgetManagerSystem.OpenBattleChatBox() -- 默认位置
UGCWidgetManagerSystem.OpenBattleChatBox(Vector2D.New(0.0, 0.0)) -- 面板左上角贴屏幕左上角
UGCWidgetManagerSystem.OpenBattleChatBox(Vector2D.New(0.5, 0.5), Vector2D.New(0.5, 0.5)) -- 面板居中显示
UGCWidgetManagerSystem.OpenBattleChatBox(Vector2D.New(1.0, 1.0), Vector2D.New(1.0, 1.0)) -- 面板贴屏幕右下角
```

> 只传 (0.5,0.5) 不等于居中：默认 Alignment 为 (0,0)，表示面板左上角落在屏幕中心，面板整体偏右下；居中需同时传 Alignment(0.5,0.5)。

**关闭战斗聊天框**
`UGCWidgetManagerSystem.CloseBattleChatBox`

```lua
---关闭战斗聊天框
---生效范围：客户端
function UGCWidgetManagerSystem.CloseBattleChatBox()
```

---

### 战斗聊天入口按钮

**设置战斗聊天入口按钮显隐**
`UGCWidgetManagerSystem.SetBattleChatButtonVisibility`

```lua
---设置战斗聊天入口按钮是否可见
---生效范围：客户端
---@param IsVisibility boolean @是否可见
function UGCWidgetManagerSystem.SetBattleChatButtonVisibility(IsVisibility)
```

只隐藏 HUD 上的战斗聊天入口按钮，隐藏后仍可用 OpenBattleChatBox 正常打开面板。传 false 隐藏，传 true 显示。

```lua
UGCWidgetManagerSystem.SetBattleChatButtonVisibility(false)  -- 隐藏
UGCWidgetManagerSystem.SetBattleChatButtonVisibility(true)   -- 显示
```

两种隐藏方式的区别：

| 需求| 做法 |
| ------------ | -------------- |
| 只隐藏入口按钮，面板仍可通过 `OpenBattleChatBox` 打开 | `UGCWidgetManagerSystem.SetBattleChatButtonVisibility(false)`  |
| 连同战斗聊天面板一起隐藏 | `UGCWidgetManagerSystem.GetMainControlUI().ChatAndChatPanelCanvas:AddAdvancedCollapsedCount(1)`，恢复显示时对同一控件调用 `SubAdvancedCollapsedCount(1)` |

---

### 案例演示

在button中绑定对应代码，即可实现打开和关闭战斗聊天框与设置战斗聊天入口按钮显隐的功能，参考代码如下。

```lua
function button:Button_215_OnClicked()
    print("打开战斗聊天框")
    UGCWidgetManagerSystem.OpenBattleChatBox(
        Vector2D.New(0.5, 0.5),
        Vector2D.New(0.5, 0.5)
    )
end

function button:Button_525_OnClicked()
    print("关闭战斗聊天框")
    UGCWidgetManagerSystem.CloseBattleChatBox()
end

function button:Button_562_OnClicked()
    print("显示战斗聊天入口")
    UGCWidgetManagerSystem.SetBattleChatButtonVisibility(true)
end

function button:Button_594_OnClicked()
    print("隐藏战斗聊天入口")
    UGCWidgetManagerSystem.SetBattleChatButtonVisibility(false)
end
```

![QQ录屏20261214153609.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/UVhyoQQ%E5%BD%95%E5%B1%8F20261214153609.gif)
