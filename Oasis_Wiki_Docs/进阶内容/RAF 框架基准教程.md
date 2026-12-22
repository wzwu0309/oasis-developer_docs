---
title: "RAF 框架基准教程"
path_hash: "PRuoEF3C"
category: "wiki"
breadcrumb: "进阶内容 / RAF 框架基准教程"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=PRuoEF3C"
---

# RAF 框架基准教程

> **适用读者**：所有 UGC 开发者。不需要 UE 经验、不需要网络编程经验。
> **定位**：RAF 框架的权威入门教程。如果你来自 Unity / Roblox / 迷你世界等特定平台，读完本教程后，可以再花 10 分钟看对应平台的《概念映射》薄册，把过往经验快速对齐过来。
> **配套工程**：本教程所有示例来自 Empty_RAF 模板工程，可直接对照运行。

---


## 第 1 章 30 秒建立心智模型

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/W5JXgimage.png)

绿洲启元编辑器**自带网络同步**。你不用写"发包、收包"的代码——只要在服务端改一个数据，框架自动把它同步到客户端。

只需要记住 **3 个角色**：

| 角色 | 数量 | 干什么 | 通俗类比 |
|---|---|---|---|
| 服务端 DS（Dedicated Server，专用服务器） | 1 个 | 定规则、记账、判对错 | 银行总行 |
| 客户端 Client | 每人 1 个 | 画 UI、播动画、响应操作 | ATM 机 |
| 数据模块 DataModule | — | 双端之间的"自动同步黑板" | 银行账本 |

**一句话**：你在服务端改数据，框架自动同步到客户端——**Global DataModule 对所有客户端可见，PlayerDataModule 只对 Owner 客户端可见**（详见第 5 章）；客户端想改数据，只能发请求（RPC）让服务端改。

这就是 RAF 的全部本质。后面所有内容都是这个本质的展开。

### 端到端数据流

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/xrf3rimage.png)

```
玩家点击 UI 按钮
  ↓
View 触发 ViewModel 的 Command
  ↓
Command 调用 C2S RPC（跨网络发给服务端）
  ↓
服务端 PlayerScriptModule 校验并修改 DataModule
  ↓ (RAF 自动复制)
客户端 DataModule 镜像更新
  ↓ (ViewModel 的 DataSource 绑定)
ViewModel Property 自动更新
  ↓ (View 的 BindProperty 绑定)
UI 控件自动刷新
```

关键点：**输入通过 Command 进入服务端，权威状态只在服务端改变，结果通过 DataModule 复制回来，UI 只消费状态而不自行推测结果**。

---

## 第 2 章 最小案例：点击按钮，全服计数 +1

用一个最小案例把 RAF 的核心机制全用一遍。需求：任意玩家点击 UI 上的"加 1"按钮，全局计数 +1，所有玩家屏幕上都显示这个数字。

### 2.1 文件结构

```
Script/
├── Bootstrap/
│   ├── ClientMain.lua              ← 客户端注册入口
│   └── ServerMain.lua              ← 服务端注册入口
├── Blueprint/Prefabs/UI/
│   └── BP_CounterUI.lua          ← UI 蓝图配对脚本，负责界面绑定
└── Modules/Counter/
    ├── CounterDataModule.lua       ← 数据（自动同步黑板）
    ├── CounterPlayerModule.lua     ← 玩家逻辑 + RPC 桥梁
    ├── CounterClientModule.lua     ← 客户端逻辑（持有 VM + Widget）
    └── UI/
        └── CounterViewModel.lua    ← UI 数据层
```

### 2.2 CounterDataModule.lua（数据）

```lua
local M = {
    Count = 0,   -- 计数器，初始值 0
}

-- 告诉框架：Count 字段需要自动同步
function M:GetReplicatedProperties()
    return "Count"
end

return M
```

要点：

- **字段直接写在表上**（`Count = 0`），不要包一层 `.Fields` 子表——框架只识别模块顶层字段。
- **`GetReplicatedProperties` 返回多个字符串**（`return "A", "B"`），不要返回 table。
- **铁律**：DataModule 只声明数据，不写逻辑。RAF 不调用 DataModule 的任何生命周期方法，也不调 `OnRep_*`。

### 2.3 CounterPlayerModule.lua（玩家 RPC 桥梁）

这一份文件同时跑在双端，用 `IsServer()` 区分：

```lua
local M = {}

function M:Initialize(PlayerKey)
    -- 生命周期首参 PlayerKey 由框架传入；需要玩家身份时在这里保存到实例字段
    self.PlayerKey = PlayerKey
    if UGCGameSystem.IsServer() then
        -- 服务端分支：玩家进入 DS 时触发
        print("[Counter] 玩家进入, PK=" .. tostring(PlayerKey))
    end
    -- 客户端分支通常不写业务：客户端注册这个模块只是为了让 RPC 发送机制就位
end

-- RPC 白名单：必须声明，否则客户端调用被服务端悄悄丢弃
function M:GetAvailableRPCs()
    return { "C2S_AddCount" }
end

-- RPC 处理函数：签名只包含业务参数，RAF 不额外注入 PlayerKey
function M:C2S_AddCount()
    if not UGCGameSystem.IsServer() then return end
    local data = UGCDataModuleManager.GetDataModule("Counter.Data")
    data.Count = data.Count + 1
    -- 改完就完事！框架自动把新 Count 同步给所有客户端
end

return M
```

关键概念：

- **`C2S_` 前缀**：`C2S` = Client to Server（客户端→服务端），可靠传输（保证送达）。框架靠函数名前缀识别 RPC 并路由。全部前缀见第 6 章。
- **PlayerKey**：玩家的数字标识，本次连接内有效。PlayerScriptModule 的**生命周期**首参由框架传入 PlayerKey（如 `Initialize(PlayerKey)`），需要玩家身份时在生命周期里保存到实例字段；**RPC 处理函数的签名只包含业务参数，框架不注入 PlayerKey**。
- **白名单**：`GetAvailableRPCs()` 返回所有允许路由的 RPC 名。这是安全机制——没声明的函数，客户端发来的调用包会被服务端直接丢弃（不报错）。
### 2.4 CounterClientModule.lua（持有 VM 和 Widget）

客户端模块是 ViewModel（UI 数据层）和 Widget（UI 画面）的"管家"：数据就绪后创建它们、提供给 View、退出时销毁。

```lua
local CounterViewModel = UGCGameSystem.UGCRequire("Script.Modules.Counter.UI.CounterViewModel")

local M = {
    WidgetPath = "Asset/Blueprint/Prefabs/UI/BP_CounterUI.BP_CounterUI_C",
}

function M:Initialize()
    self.ViewModel = nil
    self.Widget = nil
end

-- 提供给 View 的获取方法（View 在 Construct 时调用，见 2.6）
function M:GetViewModel()
    return self.ViewModel
end

function M:PostInitialize()
    -- 等数据复制就绪后创建 VM 和 Widget（Initialize 时复制数据未必到达）
    local PC = UGCGameSystem.GetLocalPlayerController()
    self.ViewModelReadyTask = UGCAsyncUtility.AsyncIfThen(
        function() return UGCDataModuleManager.GetDataModule("Counter.Data") ~= nil end,
        function()
            -- ① 创建并持有 ViewModel
            if not self.ViewModel then
                self.ViewModel = CounterViewModel:New()
            end
            -- ② 按项目现有流程创建并挂载 Widget
            if not self.Widget and PC then
                local class = UGCObjectUtility.LoadClass(
                    UGCGameSystem.GetUGCResourcesFullPath(self.WidgetPath))
                if class then
                    self.Widget = UserWidget.NewWidgetObjectBP(PC, class)
                    UGCWidgetManagerSystem.AddChildToUISlotByWidget(
                        self.Widget, "UI.UISlot.MainUISlot_High", 10)
                end
            end
            self.ViewModelReadyTask = nil
        end,
        { Watched = PC, Interval = 0.5, Timeout = 30 }
    )
end

function M:Finalize()
    -- 先取消仍在等待的任务，再销毁 Widget 和 VM
    if self.ViewModelReadyTask then
        self.ViewModelReadyTask:Cancel()
        self.ViewModelReadyTask = nil
    end
    if self.Widget then
        self.Widget:RemoveFromParent()
        self.Widget = nil
    end
    if self.ViewModel then
        self.ViewModel:Destroy()
        self.ViewModel = nil
    end
end

return M
```

要点：

- **`AsyncIfThen` 轮询等待**：客户端 Initialize/PostInitialize 执行时，服务端的复制数据可能还在网络上传输。轮询等数据就绪后再创建 VM 是最可靠的方式（`SetDataSource` 建立时需要 DataModule 已存在）。
- **谁创建谁销毁**：VM 和 Widget 都由本模块创建并持有，所以在 `Finalize` 里由它销毁。View 不销毁 VM。

### 2.5 CounterViewModel.lua（UI 数据层）

```lua
local M = UGCUIManagerSystem.NewViewModel()

function M:OnInitialize(PM)
    -- ① 声明 Property（OnInitialize 内 self.X = value 会注册为可观察属性）
    self.Count = 0

    -- ② 绑定 DataModule：DS 改了 Count，VM 的 Count 自动更新，View 自动刷新
    PM:SetDataSource("Count", "Counter.Data", "Count")

    -- ③ 创建 Command：View 上的按钮点击会触发它
    self:CreateCommand("AddCount", function()
        -- 获取本地玩家模块，发送 RPC（只传业务参数，不传模块名或 PlayerController）
        local psm = UGCScriptModuleManager.GetLocalPlayerScriptModule("Counter.Player")
        if psm then
            psm:C2S_AddCount()
        end
    end)
end

return M
```

关键概念：

- **可观察属性**：`OnInitialize` 执行期间框架处于"声明阶段"，`self.X = value` 被元表拦截注册为 Property。声明阶段结束后，再 `self.X = value` 就会触发变化通知（驱动 View 刷新）。`self._X`（下划线开头）是私有状态，不注册为 Property。
- **PM（PropertyModifier）**：框架在 `OnInitialize` 时注入的工具对象，提供 `SetDataSource`（绑定 DataModule 字段）和 `SetComputeFunc`（计算属性）。必须先声明 Property 再绑定，否则报 `Property 'X' not found`。
- **Command**：MVVM 里 View 触发 VM 行为的入口。按钮点击 → 触发命令 → 发 RPC，这是客户端请求服务端的标准路径。
### 2.6 UI蓝图对应Lua脚本（UI 画面）

先在编辑器里创建 UI 蓝图：新建 Widget Blueprint 命名 `BP_CounterUI`，拖一个 TextBlock（命名 `TextBlock_Count`）和一个 Button（命名 `Button_Add`），**每个要在 Lua 里访问的控件都要在 Details 面板勾选 `Is Variable`**（否则 `self.控件名` 是 nil，绑定静默失败），编译保存。
> 本例将蓝图保存在 Asset/Blueprint/Prefabs/UI 目录下。如果保存到其他目录，请同步修改 CounterClientModule.lua 中的 WidgetPath。

打开蓝图配对的 Lua 脚本 Script/Blueprint/Prefabs/UI/BP_CounterUI.lua，用下方代码替换默认脚本。CounterClientModule 会先创建 ViewModel，再创建并挂载 Widget。Widget 执行 Construct() 时，脚本会将文本和按钮绑定到这个 ViewModel。
```lua
local BP_CounterUI = UGCUIManagerSystem.NewView()

function BP_CounterUI:Construct()
      -- 接入客户端模块持有的 ViewModel。
     local ClientModule = UGCScriptModuleManager.GetScriptModule("Counter.Client")
     local ViewModel = ClientModule and ClientModule:GetViewModel()
     if not ViewModel then return end
     self:SetupViewModel(ViewModel)

    -- 绑定属性：VM 的 Count 属性 → 文本控件（NumberToString 把数字转成文本）
    self:BindProperty(self.TextBlock_Count, self.VMProperties.Count, EUGCViewBindType.Text, "NumberToString")

    -- 绑定命令：按钮点击（OnClicked 事件委托）触发 VM 的 AddCount 命令
   self:BindCommand(self.Button_Add, self.Button_Add.OnClicked, self.VMCommands.AddCount)
end

function BP_CounterUI:Destruct()
    self:CleanUp()  -- 解除本 View 的绑定（不销毁 VM，VM 归 ClientScriptModule 管）
end

return BP_CounterUI
```

要点：

- `Construct()` 是 UMG Widget 的原生生命周期，Widget 创建时触发。
- `BindProperty(控件, 属性访问器, 绑定类型, Converter?)`：常用绑定类型 `EUGCViewBindType.Text` / `.Visibility` / `.Progress`（全部预设 BindType 见 §7.6）；Converter 如 `"NumberToString"`（数字转文本，全部预设 Converter 见 §7.6）。
- `BindCommand(控件, 事件委托, 命令)`：第二参数直接把控件的**事件委托对象**传进去（如 `self.Button_Add.OnClicked`、`self.CheckBox_Main.OnCheckStateChanged`），不是事件名字符串。

### 2.7 Bootstrap 注册

**`ServerMain.lua`**：

```lua
ScriptModules = _ENV.ScriptModules or {}
DataModules   = _ENV.DataModules or {}

DataModules.CounterData = UGCDataModuleManager.RegisterDataModule({
    Name = "Counter.Data",
    Path = "Script.Modules.Counter.CounterDataModule",
    bReplicated = true,   -- 开启自动同步
})

-- 本案例使用 RPC，PlayerScriptModule 需双端注册
ScriptModules.CounterPlayer = UGCScriptModuleManager.RegisterPlayerScriptModule({
    Name = "Counter.Player",
    Path = "Script.Modules.Counter.CounterPlayerModule",
})

return {}
```

**`ClientMain.lua`**：

```lua
ScriptModules = _ENV.ScriptModules or {}
DataModules   = _ENV.DataModules or {}

-- DataModule 镜像注册（与 ServerMain 同名同 Path，客户端靠它接收同步）
DataModules.CounterData = UGCDataModuleManager.RegisterDataModule({
    Name = "Counter.Data",
    Path = "Script.Modules.Counter.CounterDataModule",
    bReplicated = true,
})

ScriptModules.CounterClient = UGCScriptModuleManager.RegisterClientScriptModule({
    Name = "Counter.Client",
    Path = "Script.Modules.Counter.CounterClientModule",
})

-- 使用 RPC 的 PlayerScriptModule 必须双端注册（客户端注册只为 RPC 发送机制就位）
ScriptModules.CounterPlayer = UGCScriptModuleManager.RegisterPlayerScriptModule({
    Name = "Counter.Player",
    Path = "Script.Modules.Counter.CounterPlayerModule",
})

return {}
```

**还必须在 `DA_GameModeGeneral` 资产中配置入口路径**：

- `ServerMainPath 配置为 Script.Bootstrap.ServerMain`
- `ClientMainPath 配置为 Script.Bootstrap.ClientMain`
![屏幕截图 2026-11-25 120151.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/0vrgD%E5%B1%8F%E5%B9%95%E6%88%AA%E5%9B%BE%202026-11-25%20120151.png)

路径用点号分隔、不带 `.lua` 后缀。只创建脚本文件而不配置路径时，入口不会被加载，模块注册不会执行。

**跑通后的数据流**：点按钮 → `BindCommand` 触发 Command → `psm:C2S_AddCount()` 发 RPC → 服务端 `C2S_AddCount` 改 `data.Count` → 自动复制到所有客户端 → VM 的 `SetDataSource` 更新 Property → View 的 `BindProperty` 刷新文本。**这就是 RAF 的全部，剩下的都是细节和扩展。**

---

## 第 3 章 Bootstrap 与模块注册

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/hM6VAimage.png)

### 3.1 五种模块类型

| 模块类型 | 注册 API | 实例数 | 职责 |
|---|---|---|---|
| ServerScriptModule | `RegisterServerScriptModule` | 全局 1 个 | 服务端全局逻辑（刷怪、计时、规则判定） |
| ClientScriptModule | `RegisterClientScriptModule` | 全局 1 个 | 客户端全局逻辑（VM/Widget 管理、本地输入） |
| PlayerScriptModule | `RegisterPlayerScriptModule` | 每玩家 1 个 | 玩家个人逻辑 + RPC 桥梁（**使用 RPC 时必须双端注册**） |
| Global DataModule | `RegisterDataModule` | 全局 1 个 | 全服共享同步数据（比分、倒计时） |
| PlayerDataModule | `RegisterPlayerDataModule` | 每玩家 1 个 | 每人独立同步数据（血量、金币） |

> ⚠️ `UGCGameSystem` / `UGCDataModuleManager` / `UGCScriptModuleManager` / `UGCUIManagerSystem` / `UGCAsyncUtility` / `UGCDelegateUtility` / `UGCGenericMessageSystem` 等全局库由引擎自动暴露为全局变量，**直接用，不要 require**（require 会拿到 boolean `true`，调用报错）。只有项目自己的 `Script.*` 模块用 `UGCGameSystem.UGCRequire("Script.路径")` 加载。

### 3.2 注册配置字段

| 字段 | 含义 |
|---|---|
| `Name` | 全局唯一模块名，也是查找和 RPC 路由所用名称。建议稳定的分段命名（`业务域.子系统.职责`） |
| `Path` | 项目业务模块路径（点号分隔，不带 `.lua`） |
| `bEnableUpdate` | ScriptModule 是否启用每帧 `Update` |
| `bReplicated` | DataModule 是否接入复制（标准配置字段） |

### 3.3 多模式判断

多玩法工程在 Bootstrap 阶段用 **`UGCSubModeID`** 条件注册：

```lua
if UGCSubModeID == 1001 then
    -- 注册战斗模式模块
end
```

`UGCSubModeID` 是引擎在 Bootstrap 执行前注入的全局变量，**只保证在 Bootstrap 执行期间存在**——生命周期开始后不要再读它。单玩法工程可以不写模式判断。

### 3.4 双端注册规则

| 模块 | 规则 |
|---|---|
| ServerScriptModule | 只在 ServerMain 注册 |
| ClientScriptModule | 只在 ClientMain 注册 |
| PlayerScriptModule | **使用任意 C2S/S2C RPC 时**必须在两端用相同 Name 注册；不使用 RPC 的可按需单端注册 |
| 开启复制的 DataModule | **两端都要用相同 Name 和 Path 注册**（客户端是镜像，不注册拿不到同步数据） |

双端注册不意味着业务逻辑在两端各执行一次——服务端仍是权威端，PlayerScriptModule 的业务逻辑用 `UGCGameSystem.IsServer()` 守护。

---

## 第 4 章 ScriptModule：业务逻辑载体

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/TId8nimage.png)

### 4.1 只有 4 个生命周期 hook 生效

| Hook | 触发时机 | 推荐职责 |
|---|---|---|
| `Initialize(...)` | 模块创建后 | 初始化自身状态，不假设其他模块已就绪 |
| `PostInitialize(...)` | 服务端：对局进入等待/开始阶段后；客户端：GameState 开始后 | 建立跨模块订阅，启动依赖其他模块的逻辑 |
| `PreFinalize(...)` | 销毁前 | 停止任务、解除订阅（客户端全局模块的清理不要只放这里） |
| `Finalize(...)` | 销毁 | 兜底清理：解除订阅、销毁 VM/Widget、清空引用 |

要点：

- **PlayerScriptModule 的四个生命周期首参都由框架传入 PlayerKey**：`function M:Initialize(PlayerKey)`。全局模块生命周期没有玩家参数。
- **全局模块生命周期顺序是未定义的**（不要依赖注册先后）。跨模块依赖放 PostInitialize + 订阅/轮询；客户端复制数据在 Initialize 时不保证到达。
- **`Update` 不算生命周期 hook**，是独立的可选逐帧回调：注册时设 `bEnableUpdate=true` 才生效，PostInitialize 后启动、PreFinalize 时停止。全局模块签名 `Update(dt)`，玩家模块 `Update(dt, PlayerKey)`。能降低频率的逻辑优先用 `UGCGameSystem.SetTimer` 或异步轮询。
- **`PlayerEnter` / `PlayerExit` / `PlayerLost` / `PlayerReconnected` / `MainUIInitialize` 等方法名声明了也不会被调用**（死代码）。玩家进出用 GMP 消息监听（见第 11 章）；自己玩家的进出场也可以用 PlayerScriptModule 的 Initialize/Finalize。
- 玩家状态存到该玩家的实例字段或 PlayerDataModule，**不要存到 PlayerScriptModule 的原型表/共享模块表上**。

### 4.2 获取模块实例

| 需求 | API |
|---|---|
| 获取全局模块 | `UGCScriptModuleManager.GetScriptModule(Name)` |
| 获取指定玩家模块 | `UGCScriptModuleManager.GetPlayerScriptModule(PlayerKey, Name)` |
| 获取本地玩家模块（仅客户端） | `UGCScriptModuleManager.GetLocalPlayerScriptModule(Name)` |

---

## 第 5 章 DataModule：自动同步的数据

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/EQRRwimage.png)

### 5.1 两种 DataModule 的可见性

| 类型 | 复制可见性 |
|---|---|
| Global DataModule | 开启复制后**对所有客户端**可见 |
| PlayerDataModule | 开启复制后**只对 Owner 客户端**可见 |

`DataModule:GetReplicatedClients()` 目前不改变上述可见性，不要依赖它实现队伍级复制。**需要让其他玩家看到某名玩家的数据时，由服务端把结果扇出到 Global DataModule，或分别写入目标玩家各自的 PlayerDataModule**。

### 5.2 读写与监听

```lua
-- 获取（UGCDataModuleManager 的静态方法）
local data = UGCDataModuleManager.GetDataModule("Match.Data")
local pdata = UGCDataModuleManager.GetPlayerDataModule(PlayerKey, "Player.Data")

-- 服务端直接赋值即可触发复制
data.Score = data.Score + 1

-- 监听字段变化（回调收到新值、旧值）
local del = UGCDataModuleManager.GetDataModifiedDelegate(data, "Score")
del:Add(function(newVal, oldVal)
    print("Score:", oldVal, "->", newVal)
end)
```

要点：

- **客户端只能读，不能写**。客户端写 DataModule 字段只影响本地镜像，不会同步到 DS，RAF 也不会报错——写入处建议加 `if not UGCGameSystem.IsServer() then return end` 防御。
- **初始数据到达也会触发通知**：客户端复制数据到达时会触发相应 Delegate 通知，所以同一个监听既可用于初始展示，也可用于后续增量刷新。
- **嵌套表**：`data.Heroes[1] = x` 这类成员修改和整字段重赋值都能被观察。但批量修改时建议先在临时变量中算好，再一次性整体回写（`data.Heroes = newHeroes`），语义更清晰、避免中间态通知。
- **同帧连续写同一字段**：本地 Delegate 按每次变化触发；网络接收端通常只看到最终值。不希望消费者看到中间态，就先合并计算再写入。
- **高频数据不要走 DataModule**（如每帧位置）——那是 UE 原生 Actor Replication 的职责。
- 不需要复制的临时状态可以留在 DataModule 里（不写进 `GetReplicatedProperties` 即可），两端各自独立维护。

### 5.3 Path 的键类型：string 还是 number

所有接收 DataModule Path 的 API 共用同一套路径规则——**普通路径段表示 string 键，`[数字]` 表示 number 键**，每层用 `.` 分隔：

| Path | 对应 Lua 访问 | 键类型 |
|---|---|---|
| `Players.Name` | `Data.Players.Name` | string |
| `Players.1.Name` | `Data.Players["1"].Name` | string（数字外观仍是 string） |
| `Players.[1].Name` | `Data.Players[1].Name` | number |
| `Matrix.[1].[2]` | `Data.Matrix[1][2]` | 两层 number |
| `Weights.[1.5]` | `Data.Weights[1.5]` | number（负数/小数也可以） |

规则要点：

- **统一写带点的标准格式** `Players.[1].Name`，不写 `Players[1].Name`——保证你写的监听 Path 与框架数据变更产生的标准 Path 一致。
- 同一个 table 可以同时有 number 键 `1` 和 string 键 `"1"`，监听时必须用对应写法区分。
- 适用范围：`GetReplicatedProperties()` 的嵌套路径、`GetDataModifiedDelegate(data, Path)`、MVVM 的 `SetDataSource(...)` 和 `MVVMCollection:SetDataSource(...)`。

```lua
-- 监听 number 键数组的第一个元素
data.SelectedHeroes = { 101, 102, 103 }
local d1 = UGCDataModuleManager.GetDataModifiedDelegate(data, "SelectedHeroes.[1]")

-- 监听 string 键（注意与上面的区别）
data.PlayerNames = { ["1"] = "Alice" }
local d2 = UGCDataModuleManager.GetDataModifiedDelegate(data, "PlayerNames.1")
```

---

## 第 6 章 RPC：客户端与服务端的受约束调用

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/29Kciimage.png)

### 6.1 前缀命名约定

RAF 用函数名前缀识别 RPC 方向与可靠性（替代 UE 的 UFUNCTION 宏）：

| 前缀 | 方向与语义 |
|---|---|
| `C2S_` | 客户端→服务端，**可靠** |
| `C2S_Unreliable_` | 客户端→服务端，不可靠 |
| `S2C_` | 服务端→客户端，**可靠** |
| `S2C_Unreliable_` | 服务端→客户端，不可靠 |

**PlayerScriptModule 只支持以上四种点对点 RPC，不支持 Multicast。** 服务端需要向全部客户端广播时，使用 `UGCGenericMessageSystem.SendAllClientMessage`（见第 10 章）。

**可靠 RPC 直接写方向前缀，不额外写 Reliable**。这些前缀是 RPC 专用命名空间——带前缀的函数必须作为 RPC 使用并加入白名单，不要把它们当普通本地方法。

### 6.2 使用流程

1. 双端注册同名 PlayerScriptModule。
2. 模块实现 `GetAvailableRPCs()` 返回所有允许路由的 RPC 名。
3. 接收端实现处理函数。**函数签名只包含业务参数，RAF 不额外注入 PlayerKey**——需要玩家身份时，在 `Initialize(PlayerKey)` 阶段把它保存到实例字段，RPC 处理函数里通过 `self` 读取。
4. 发送端先取得正确玩家的 PlayerScriptModule 实例再调用。**调用时只传业务参数，不传 PlayerController 或模块名**——RAF 会根据玩家模块实例自动解析目标连接和模块名。多传 PC 或模块名会挤占业务参数槽位，导致 RPC 静默丢弃。
5. 服务端收到请求后先校验玩家身份、权限、参数范围和当前状态，再修改权威数据。

```lua
-- 客户端发送（只传业务参数，不传模块名和 PC）
local psm = UGCScriptModuleManager.GetLocalPlayerScriptModule("Counter.Player")
if psm then
    psm:C2S_SetReady(true)
end

-- 服务端接收（签名只含业务参数）
function M:C2S_SetReady(bReady)
    if not UGCGameSystem.IsServer() then return end
    -- 校验后写权威数据
end

function M:GetAvailableRPCs()
    return { "C2S_SetReady" }
end
```

---

## 第 7 章 MVVM：数据驱动的 UI

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/7J3Fjimage.png)

### 7.1 三个角色与全局入口

| 角色 | 职责 |
|---|---|
| ViewModel (VM) | 声明可绑定 Property、计算属性、Command、Collection；通过 DataSource 连接 DataModule |
| View | 绑定 UMG 控件与 VM，不保存权威业务状态 |
| ClientScriptModule | VM 和 Widget 的"管家"：创建、持有、提供获取、销毁 |

数据流是单向的：DataModule 字段变化 → DataSource 同步 VM Property → Property 通知 View → View 刷新控件。VM 不需要逐个找控件设文本，View 也不需要知道数据来自哪个服务端模块。

> DataSource 不是刷新的唯一入口：在业务代码中**直接修改已声明的普通 Property**，同样会触发变化通知并刷新绑定的 UI。DataSource 适合权威/复制状态；直接赋值适合纯本地的临时/交互状态。同一 Property 建议明确一种主要更新方式。

所有 MVVM 对象都由全局库 **`UGCUIManagerSystem`** 创建（不 require，直接用）：

| API | 用途 |
|---|---|
| `NewViewModel()` | 创建 ViewModel 原型 |
| `NewView()` | 创建 View 原型 |
| `NewItemView()` | 创建 ItemView（列表项）原型 |
| `NewCollectionBinder()` | 创建自定义列表 Binder 原型（见 §7.5） |
| `RegisterWidgetUpdater(BindType, UpdaterFunc)` | 注册自定义绑定类型（见 §7.6） |
| `RegisterConverter(Name, ConverterFunc)` | 注册自定义值转换器（见 §7.6） |

### 7.2 ViewModel：声明状态与命令

#### 定义与创建

```lua
local PlayerPanelViewModel = UGCUIManagerSystem.NewViewModel()

-- OnInitialize 首参固定是 PropertyModifier（PM），之后的参数由 New(...) 传入
function PlayerPanelViewModel:OnInitialize(PM, PlayerName)
    self.PlayerName = PlayerName or ""   -- 非下划线字段 → 声明为 Property
    self.Health = 100
    self._bLoading = false               -- 下划线开头 → 私有状态，不参与通知
end

return PlayerPanelViewModel
```

调用原型的 `New(...)` 创建实例，参数原样传给 `OnInitialize`：

```lua
local VM = PlayerPanelViewModel:New("Player 1")
```

实例提供三个**只读**对象表供 View 绑定：

| 表 | 内容 |
|---|---|
| `VM.Properties` | Property 对象 |
| `VM.Commands` | Command 对象 |
| `VM.Collections` | MVVMCollection 对象 |

#### Property：声明、读取与监听

业务代码直接读写字段即可（运行期赋值自动通知所有绑定）：

```lua
local cur = VM.Health
VM.Health = 80   -- 触发变化通知，绑定的 UI 自动刷新
```

需要手动监听时，通过 `Properties` 取 Property 对象：

```lua
local function OnHealthChanged(newVal, oldVal)
    print(oldVal, "->", newVal)
end
VM.Properties.Health:AddListener(OnHealthChanged)
VM.Properties.Health:RemoveListener(OnHealthChanged)
```

通常 View 用 `BindProperty` 即可，不需要业务手动监听。
#### DataSource：绑定 DataModule 字段

`PM:SetDataSource(PropertyName, DataModuleOrName, Path)` 把 DataModule 字段**单向**同步到已声明的 Property（目标 Property 必须先 `self.X = 初值` 声明）：

```lua
function PlayerPanelViewModel:OnInitialize(PM)
    self.Health = 0
    -- 第二参数传 DataModule 注册名
    PM:SetDataSource("Health", "Battle.PlayerData", "Health")

    self.FirstPlayerName = ""
    -- 嵌套字段用 Path 规则（普通段=string 键，[数字]=number 键，见 §5.3）
    PM:SetDataSource("FirstPlayerName", "Battle.PlayerData", "Players.[1].Name")
end
```

第二参数也可以传 `UGCDataModuleManager` 获取的 **DataModule 实例**（适合 PlayerDataModule 这类需要先按 PlayerKey 获取的场景）：

```lua
function PlayerPanelViewModel:OnInitialize(PM, PlayerData)
    self.Gold = 0
    PM:SetDataSource("Gold", PlayerData, "Gold")
end
```

要点：DataSource 建立时同步当前值并监听后续变化；直接修改绑了 DataSource 的 Property 不会反向写 DataModule，且后续 DataModule 变化仍会覆盖它——同一 Property 明确一种主要更新方式。

#### SetComputeFunc：计算属性

```lua
function PlayerPanelViewModel:OnInitialize(PM)
    self.Health = 100
    self.MaxHealth = 100
    self.HealthRatio = 1

    local vm = self
    PM:SetComputeFunc("HealthRatio", function()
        local h = vm.Health        -- 在分支前先读出所有依赖
        local max = vm.MaxHealth
        return max > 0 and h / max or 0
    end)
end
```

- **依赖收集**：首次计算时实际读取到的 `vm.X` 自动注册为依赖。有 `if` / `and` / `or` 短路时，在分支前读取所有可能依赖，否则漏注册的依赖变化不会触发重算。
- `SetComputeFunc` 不接收 DataSources——计算依赖 DataModule 时，先 `SetDataSource` 绑普通 Property，再让计算函数读这些 Property。
- `SetDataSource` 与 `SetComputeFunc` 对同一 Property **互斥**。
- Collection 不属于 Property 依赖系统；需要随 Collection 变化的派生值，在集合操作路径中同步更新普通 Property。

#### Command：用户操作

```lua
function PlayerPanelViewModel:OnInitialize(PM)
    self.bCanSubmit = true

    -- 执行函数首参是所属 ViewModel（闭包已捕获外层 self 时可用 _ 丢弃）
    self:CreateCommand("Submit", function(owner, requestId)
        owner._lastRequestId = requestId
        owner:DoSubmit()
    end)
end
```

通常由 View 的 `BindCommand` 把控件事件连到 Command；业务也可以直接执行并取结果：

```lua
local bSuccess, result = VM.Commands.Submit:Execute(1001)
```

**SetCanExecute 限制执行条件**，两种写法：

```lua
-- 写法 1：传 boolean Property——状态变化时自动同步绑定控件的 Enabled（推荐）
self:CreateCommand("Submit", function(owner) owner:DoSubmit() end)
    :SetCanExecute(self.Properties.bCanSubmit)

-- 写法 2：传判断函数——只在 CanExecute/Execute 时检查，不自动刷新控件 Enabled
command:SetCanExecute(function(owner)
    return not owner._bSubmitting
end)
```

#### Collection 与生命周期

```lua
-- OnInitialize 中创建可观察列表（详见 §7.4）
self:CreateCollection("BuffItems")
```

共享 VM 由 ClientScriptModule 持有并在 `Finalize` 销毁（完整模式见 §7.7）。`VM:Destroy()` 会统一清理其 Property、Command、Collection 和数据订阅；有额外资源要清理时，项目可实现 `VM:OnDestroy()`。
### 7.3 View：绑定控件

#### SetupViewModel 与绑定入口

```lua
local PlayerPanelView = UGCUIManagerSystem.NewView()

function PlayerPanelView:Construct()
    local module = UGCScriptModuleManager.GetScriptModule("Battle.UI.Client")
    local VM = module and module:GetPlayerPanelViewModel()
    if not VM then return end

    self:SetupViewModel(VM)   -- 之后才能访问绑定对象
    -- self.VMProperties.X / self.VMCommands.Y / self.VMCollections.Z
end

function PlayerPanelView:Destruct()
    self:CleanUp()   -- 解除本 View 的全部绑定（不销毁共享 VM）
end

return PlayerPanelView
```

`SetupViewModel` 完成后可访问 `self.VMProperties` / `self.VMCommands` / `self.VMCollections`，也可用 `self:GetViewModel()` 取 VM 实例。**调用任何绑定 API 前必须先 SetupViewModel**。

#### BindProperty：绑定 Property

```lua
self:BindProperty(self.Text_Health, self.VMProperties.Health, EUGCViewBindType.Text)
```

预设 BindType（值怎么写进控件）：

| `EUGCViewBindType` | 输入值 | 效果 |
|---|---|---|
| `Text` | string/number 等 | 调 `SetText`（nil 显示空文本） |
| `Visibility` | ESlateVisibility | 调 `SetVisibility` |
| `Enabled` | boolean | 调 `SetIsEnabled` |
| `Color` | `{R,G,B,A}` 或颜色字符串 | 调 `SetColorAndOpacity` / `SetColorRGBStr` |
| `Image` | Texture 或资源路径 | 设置 Image 的 Brush |
| `Progress` | 0~1 number | 调 `SetPercent` |
| `CheckBox` | boolean | 调 `SetIsChecked` |
| `Slider` | number | 调 `SetValue` |
| `Switcher` | number 索引 | 调 `SetActiveWidgetIndex` |

第 4 参数是可选 Converter：传**注册名**（见 §7.6）或直接传**内联函数**：

```lua
self:BindProperty(self.Text_Gold, self.VMProperties.Gold, EUGCViewBindType.Text,
    function(value) return tostring(value or 0) .. " G" end)
```

绑定时立即把当前值推送到控件，后续 Property 变化继续刷新。

#### BindCommand：绑定控件事件（三种写法）

`BindCommand(控件, 事件委托, 处理器)` 的**第二参数直接把控件的事件委托对象传进去**（如 `self.Button_Submit.OnClicked`），不是事件名字符串；第三参数支持三种形式：

```lua
-- 写法 1（推荐）：直接传 VM Command——SetCanExecute 用 Property 时自动同步控件 Enabled
self:BindCommand(self.Button_Submit, self.Button_Submit.OnClicked, self.VMCommands.Submit)

-- 写法 2：传 View 方法名字符串
self:BindCommand(self.Button_Close, self.Button_Close.OnClicked, "OnCloseClicked")

-- 写法 3：传函数（首参是 View）
self:BindCommand(self.Button_Close, self.Button_Close.OnClicked, function(view)
    view:SetVisibility(ESlateVisibility.Collapsed)
end)
```

#### BindCollection 与 SetupBindings

```lua
-- 绑定 Collection 到列表控件（默认 ReuseList 适配器，见 §7.5）
self:BindCollection(self.List_Heroes, self.VMCollections.HeroItems)

-- 批量绑定多个 Property（只处理 Property，不含 Command/Collection）
self:SetupBindings({
    { Widget = self.Text_Name, Property = self.VMProperties.PlayerName, BindType = EUGCViewBindType.Text },
    { Widget = self.Progress_HP, Property = self.VMProperties.HealthRatio, BindType = EUGCViewBindType.Progress },
})
```
### 7.4 Collection 与 ItemView（列表 UI）

ViewModel 里 `self:CreateCollection("HeroItems")` 创建可观察列表；View 里 `BindCollection` 映射到列表控件；每个列表项由 **ItemView**（`UGCUIManagerSystem.NewItemView()`）绑定独立的 Item ViewModel。

#### Collection 操作（索引全部 1-based）

```lua
local heroes = VM.Collections.HeroItems
heroes:Add(item)
heroes:AddRange({itemA, itemB})
heroes:Insert(1, item)
heroes:Set(1, newItem)
heroes:Remove(item)
heroes:RemoveAt(1)
heroes:Clear()
heroes:Sort(function(l, r) return l.SortIndex < r.SortIndex end)
```

查询：

```lua
local first = heroes:Get(1)
local n = heroes:Count()
local items = heroes:GetItems()   -- 内部数组引用，只读！增删改必须走 API 才会发通知
local found, idx = heroes:Find(function(item) return item.Id == targetId end)
local enabled = heroes:Filter(function(item) return item.bEnabled end)
```

手动监听结构变化：

```lua
local function OnChanged(info)
    print(info.Action, info.Index)   -- Action: Add/BatchAdd/Insert/Remove/Replace/Reset/Sort
end
heroes:AddListener(OnChanged)
heroes:RemoveListener(OnChanged)
```

#### Collection 接 DataModule 数组

```lua
local coll = self:CreateCollection("HeroItems")
coll:SetDataSource("Lobby.Data", "Groups.[1].Heroes", function(rawHero)
    return HeroItemViewModel:New(rawHero)   -- ItemFactory 可选，省略时直接用原始数据
end)
```

建立时同步当前数组，源数组后续变化时重建 Collection。PlayerDataModule 数据源应在本地玩家和数据就绪后建立。

#### Item 生命周期

Item ViewModel 由 Collection 独占时开启自动销毁（移除/替换/清空/销毁时自动对被移出 Item 调 `Destroy()`）：

```lua
coll:SetAutoDestroyItems(true)
```

Item 被多个集合共享时不要开启，由明确的拥有者管理。VM 拥有的 Collection 会在 `VM:Destroy()` 中统一销毁，业务不用重复调 `coll:Destroy()`。

#### ItemView：列表项绑定

```lua
local HeroItemView = UGCUIManagerSystem.NewItemView()

function HeroItemView:OnSetup()
    local vm = self:GetViewModel()
    if not vm then return end
    self:BindProperty(self.Text_HeroName, vm.Properties.HeroName, EUGCViewBindType.Text)
    self:BindCommand(self.Button_Select, self.Button_Select.OnClicked, vm.Commands.Select)
end

-- 有额外清理逻辑时实现（可选）
function HeroItemView:OnDestruct()
    self._cached = nil
end

return HeroItemView
```

列表控件复用 Item Widget 时，框架会先清理旧绑定再调 `OnSetup()`——ItemView 里绑定的 Property/Command 必须属于当前 `SetupWithViewModel` 设置的 Item VM。
### 7.5 CollectionBinder：列表控件适配（进阶）

`BindCollection` 默认使用内置的 ReuseList 适配器，要求列表项 Widget 支持 `SetupWithViewModel(Item)`。大多数列表用这个默认适配器就够了；**当你的列表控件不是 ReuseList，或需要自定义刷新策略时**，用 `NewCollectionBinder()` 创建自定义 Binder：

```lua
local CustomListBinder = UGCUIManagerSystem.NewCollectionBinder()

-- 可覆写 Hook：
--   OnBind() / OnDestroy()                Binder 开始/结束工作（把控件侧事件挂上/摘掉）
--   OnItemsAdded(info)                    Add / AddRange 后
--   OnItemInserted(info)                  Insert 后
--   OnItemsRemoved(info)                  Remove / RemoveAt 后
--   OnItemReplaced(info)                  Set 后
--   OnReset()                             初次绑定，以及 Clear / Sort 后
-- info 内含 Action / Items / Index(1-based) / OldItems / Count

function CustomListBinder:OnReset()
    self.ListWidget:Reload(self.Collection:Count())
end
CustomListBinder.OnItemsAdded    = CustomListBinder.OnReset
CustomListBinder.OnItemInserted  = CustomListBinder.OnReset
CustomListBinder.OnItemsRemoved  = CustomListBinder.OnReset
CustomListBinder.OnItemReplaced  = CustomListBinder.OnReset

return CustomListBinder
```

使用：把 **Binder 原型**（不是实例）作为 `BindCollection` 的第 4 个参数传入；第 3 个参数是可选的 Item 设置函数，省略时要显式写 `nil`：

```lua
self:BindCollection(self.CustomList, self.VMCollections.HeroItems, nil, CustomListBinder)
```

`BindCollection` 负责创建、启动并持有 Binder 实例，`View:CleanUp()` 时会销毁它——不要自己 `New()` 或重复销毁。Hook 内可用 `self.ListWidget` / `self.Collection` / `self.ItemSetupFunc`。

### 7.6 BindType 与 Converter：扩展绑定机制

**预设 Converter**（`BindProperty` 第 4 参数传枚举即可）：

| `EUGCMVVMConverterType` | 转换 |
|---|---|
| `NumberToString` | 数字 → 字符串（nil 按 0） |
| `NumberToPercent` | 比例 → 百分比文本（`0.75` → `"75%"`） |
| `BoolToVisibility` | `true` → Visible，`false` → Collapsed |
| `BoolToHitTestInvisible` | `true` → HitTestInvisible，`false` → Collapsed |
| `BoolToSelfHitTestInvisible` | `true` → SelfHitTestInvisible，`false` → Collapsed |
| `BoolToText` | `true` → `"True"`，`false` → `"False"`（要"是/否"等文案请用自定义） |

**自定义 Converter**：

```lua
-- 注册一次，多处按名使用
UGCUIManagerSystem.RegisterConverter("GoldText", function(value)
    return tostring(value or 0) .. " G"
end)
self:BindProperty(self.Text_Gold, self.VMProperties.Gold, EUGCViewBindType.Text, "GoldText")

-- 只用于一处：直接传内联函数（见 §7.3 BindProperty）
```

**自定义 BindType**（预设 9 种不够用时）：

```lua
UGCUIManagerSystem.RegisterWidgetUpdater("Opacity", function(widget, value)
    widget:SetRenderOpacity(value or 1)
end)
self:BindProperty(self.Panel_Root, self.VMProperties.PanelOpacity, "Opacity")
```

注册名在项目内稳定唯一；重复注册会覆盖同名 Updater。Converter 应保持纯粹——不发起网络请求，不修改 DataModule 等权威状态。

### 7.7 ClientScriptModule 管理 VM 与 Widget（标准模式）

完整示例见 [§2.4](#/wiki?h=PRuoEF3C&autoJump=2.4%20CounterClientModule.lua%EF%BC%88%E6%8C%81%E6%9C%89%20VM%20%E5%92%8C%20Widget%EF%BC%89)。职责清单：

1. 本地玩家及所需 DataModule 就绪后再创建 VM（用 `AsyncIfThen` 等待），避免 DataSource 找不到数据。
2. VM 保存在模块实例字段中，提供语义明确的获取方法（如 `GetViewModel()`）。
3. Widget 按项目现有流程创建和挂载（`UserWidget.NewWidgetObjectBP` + Slot 挂载），Construct 时 View 从模块取 VM 后 `SetupViewModel`。
4. 多个 View 可共享同一 VM，但都不负责销毁。
5. `Finalize()` 中先取消未完成的等待任务，再 `Widget:RemoveFromParent()`、`VM:Destroy()` 并清空引用。

---

## 第 8 章 Delegate：同端事件订阅

Delegate 用于**同一端内**的事件订阅（跨端用 RPC 或 RemoteMessage）。业务层统一使用 **UGCCommonDelegate**。

### 8.1 三种类型

| 类型 | 行为 | 适用场景 |
|---|---|---|
| `EUGCCommonDelegateType.Normal` | 可多次广播，每次只通知已订阅者 | 普通瞬时事件（默认） |
| `EUGCCommonDelegateType.Sticky` | 可多次广播，每次保存最新参数，**新订阅者立即收到最近一次结果** | 让晚订阅者立即获得最新状态（当前阶段/模式） |
| `EUGCCommonDelegateType.Latched` | **只有第一次广播有效**，永久保存首次结果；之后的广播被忽略，新订阅者收到第一次的结果 | 只完成一次的初始化/就绪信号 |

### 8.2 创建与订阅

```lua
-- 创建（供跨模块订阅的 Delegate 要在模块加载时就创建，不要延迟到 Initialize）
local MyModule = {
    OnModeChanged = UGCDelegateUtility.CreateCommonDelegate(EUGCCommonDelegateType.Sticky),
}

-- 订阅形式 1：闭包（推荐，避免参数错位）
MyModule.OnModeChanged:Add(function(newMode)
    print("Mode:", newMode)
end)

-- 订阅形式 2：成员方法 + Owner（Owner 作为回调首参注入）
MyModule.OnModeChanged:Add(self.HandleModeChanged, self)
-- 解绑用相同的 callback 和 owner
MyModule.OnModeChanged:Remove(self.HandleModeChanged, self)

-- 触发
MyModule.OnModeChanged:Broadcast("Battle")
```

要点：

- **Owner 是回调的第一个参数**。闭包与"成员方法+Owner"二选一，不要混用（闭包再传 Owner 会让 Owner 挤占首参位置）。
- **同一 callback 函数引用去重**：重复 Add 不会创建多份订阅。需要重复用底层 `UGCDelegateUtility.CreateLuaDelegate()`。
- **每个订阅都应有对应的解除路径**：通常在 Initialize/PostInitialize 订阅，PreFinalize/Finalize 解除。

---

## 第 9 章 Async：异步任务

### 9.1 轮询等待（最常用）

```lua
UGCAsyncUtility.AsyncIfThen(
    function() return UGCDataModuleManager.GetDataModule("Match.Data") ~= nil end,
    function() print("数据就绪") end,
    { Interval = 0.5, Timeout = 30 }   -- 每隔 0.5 秒检查；30 秒超时后静默放弃
)

-- 需要超时兜底时用 AsyncIfThenElse（多一个 Else 回调）
UGCAsyncUtility.AsyncIfThenElse(condFn, thenFn, elseFn, { Interval = 0.5, Timeout = 30 })
```

选项：`Interval`（轮询间隔秒，0=每帧）、`Timeout`（总超时秒）、`Watched`（关联的 UObject，对象失效时停止任务——**必须传有效 UObject，不能传 Lua table**）。

### 9.2 异步函数与并发

```lua
local InitLobby = UGCAsyncUtility.AsyncDefine(function()
    -- 单点超时（5 秒）+ 安全等待（不抛错，返回 ok, value）
    local ok, config = UGCAsyncUtility.WaitForSafe(LoadConfig(), 5)
    if not ok then return nil end

    -- 并发等待全部成功
    local required = UGCAsyncUtility.AwaitAll({ LoadIcon(), LoadModel() })
    -- 允许局部失败
    local optional = UGCAsyncUtility.AwaitAllSettled({ LoadBG(), LoadVoice() })
    -- 竞速（第一个完成者获胜，其余取消）
    local index, value = UGCAsyncUtility.AwaitAny({ WaitReady(), WaitTimeout() })
    return config
end)

-- 顶层任务必须交给 AsyncRun 驱动
UGCAsyncUtility.AsyncRun(InitLobby(), {
    Watched = UGCGameSystem.GetLocalPlayerController(),
    Timeout = 15,
})
```

要点：`AsyncDefine` 定义异步函数，调用返回 PromiseFuture；`Await` 等待子任务（失败抛错）、`AwaitSafe` 不抛错；`AsyncSleep(秒)` 暂停；未驱动的顶层任务必须 `AsyncRun` 或被 `Await` 消费。周期性任务也可以用 `UGCGameSystem.SetTimer(self, fn, 间隔秒, 是否循环)`。

---

## 第 10 章 RemoteMessage：跨端消息

RemoteMessage 是**不绑定玩家实例**的全局跨端消息，消息名即用即走、无需预注册，可靠传输。适合全局事件（回合切换、公告、系统通知）。

### 10.1 三个方向

| 方向 | 发送 API | 接收回调 |
|---|---|---|
| Client → Server | `UGCGenericMessageSystem.SendServerMessage("Msg", ...)` | 服务端回调首参是发送者 PlayerKey |
| Server → 指定 Client | `UGCGenericMessageSystem.SendClientMessage("Msg", PlayerKey, ...)` | 客户端回调只有业务参数 |
| Server → 所有 Client | `UGCGenericMessageSystem.SendAllClientMessage("Msg", ...)` | 客户端回调只有业务参数 |

### 10.2 监听与解除

```lua
-- 监听（闭包形式：只传闭包，不传 Owner）
UGCGenericMessageSystem.ListenRemoteMessage("Game.StartNotice", function(msg)
    print("[Broadcast]", msg)
end)

-- 服务端监听 C2S 消息（首参是发送者 PlayerKey）
UGCGenericMessageSystem.ListenRemoteMessage("Player.Ready", function(playerKey, bReady)
    print("Player", playerKey, "ready:", bReady)
end)

-- 解除：Message、Callback、Owner 三者必须与监听时一致
UGCGenericMessageSystem.UnListenRemoteMessage("Game.StartNotice", callback)
```

要点：

- **闭包与"成员方法+Owner"二选一**（同 Delegate 规则）。临时创建的匿名函数无法用于解除监听——保存回调引用。
- **RemoteMessage 不缓存历史消息**，监听建立前发送的消息不会补发。需要持久状态或后来者可见的数据，用 DataModule 复制，不要把 RemoteMessage 当状态存储。
- 消息名建议集中定义常量（`业务域.功能.动作` 分段命名），避免拼写漂移。
- 服务端应使用注入的 PlayerKey 识别发送者，**不信任客户端业务参数中自行上传的身份**。
- 消息参数必须是可序列化的值（number/string/bool/table），不要传函数、Delegate 或本端临时对象。

### 10.3 Handle 形式

同一模块反复收发同一消息时，可以缓存 Handle，减少消息名重复：

```lua
-- 模块加载或 Initialize 时取得 Handle
self.PhaseMessage = UGCGenericMessageSystem.GetRemoteMessageHandle("Lobby.Phase.Changed")

-- 监听 / 解除（规则与直接 API 相同）
self.PhaseMessage:Listen(self.OnPhaseChanged, self)
self.PhaseMessage:UnListen(self.OnPhaseChanged, self)

-- 发送（端侧限制与直接 API 相同）
self.PhaseMessage:SendServer(...)          -- 仅客户端
self.PhaseMessage:SendClient(playerKey, ...)  -- 仅服务端
self.PhaseMessage:SendAllClient(...)       -- 仅服务端
```

直接 API 和 Handle API 能力相同：消息只用一次时直接调全局 API；反复收发时缓存 Handle 更集中。

---

## 第 11 章 GMP 消息：引擎事件监听

GMP（GameMessageProtocol）是引擎预注册的全局消息，Lua 只能监听不能发送。玩家进出、掉线、重连、受伤等引擎事件走这里：

```lua
-- 签名：(WorldContextObject, Message, Listener, Callback)，模块内 WorldContextObject 传 self
UGCGenericMessageSystem.ListenGlobalMessage(self, "UGC.Player.PlayerEnter", self, function(playerKey)
    print("玩家进入:", playerKey)
end)

UGCGenericMessageSystem.ListenGlobalMessage(self, "UGC.PlayerPawn.PostTakeDamage", self,
    function(victimPlayer, damageCauser, instigator, damage, context)
        -- 处理受伤逻辑
    end)
```

**常用 GMP 消息**：

| 消息 | 参数 | 说明 |
|---|---|---|
| `UGC.Player.PlayerEnter` | PlayerKey | 玩家进入 |
| `UGC.Player.PlayerExit` | PlayerKey | 玩家退出 |
| `UGC.Player.PlayerLost` | PlayerKey | 玩家掉线（可能重连） |
| `UGC.Player.PlayerReconnect` | PlayerKey | 玩家重连 |
| `UGC.PlayerPawn.PawnSpawn` | PlayerKey | 角色出生 |
| `UGC.PlayerPawn.PostTakeDamage` | Victim, Causer, Instigator, Damage, Context | 受伤后 |
| `UGC.Game.GameStart` / `UGC.Game.GameEnd` | — | 游戏开始/结束 |

> **两种"玩家进出"感知方式的分工**：处理**自己玩家**的进出场（初始化该玩家数据）用 PlayerScriptModule 的 Initialize/Finalize；**全局模块感知所有玩家**进出、或需要区分掉线/正常退出/重连，用 GMP 消息。

---

## 第 12 章 通信方式选型

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/f7reAimage.png)

| 需求 | 推荐机制 |
|---|---|
| 监听玩家进入、掉线、受伤等引擎事件 | GMP 消息 |
| 某对象内部的一组强关联订阅者（同端） | UGCCommonDelegate |
| 玩家客户端请求服务端执行个人操作 | PlayerScriptModule RPC（C2S） |
| 服务端向某玩家回传其模块结果 | PSM RPC（S2C）或 S2C RemoteMessage（同一业务链路保持一致） |
| 服务端广播全局事件给所有客户端 | RemoteMessage |
| 持久状态同步并自动驱动 UI | DataModule 复制 + MVVM |

选择原则：操作天然属于某名玩家且需要白名单约束 → PSM RPC；事件不属于某个玩家模块或需要广播 → RemoteMessage；结果是持续状态且后来者也要看到 → DataModule。

---

## 第 13 章 踩坑速查

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/nM3iZimage.png)

| # | 坑 | 症状 | 解决 |
|---|---|---|---|
| 1 | DA_GameModeGeneral 未配入口路径 | Bootstrap 不执行 | 设置 `Script.Bootstrap.ServerMain` / `ClientMainPath` |
| 2 | require UGC* 全局库 | 拿到 boolean true，调用报错 | 直接用全局变量，只有 `Script.*` 用 UGCRequire |
| 3 | 使用 RPC 的 PSM 未双端注册 | 客户端 RPC 调用报错 | ServerMain 和 ClientMain 同名注册（不用 RPC 可单端） |
| 4 | `GetAvailableRPCs()` 未声明 | RPC 到达 DS 被静默丢弃 | 返回所有 RPC 函数名列表 |
| 5 | RPC 调用多传了 PC 或模块名 | 挤占业务参数槽位，RPC 静默丢弃 | 只传业务参数；目标连接和模块名由框架从模块实例解析 |
| 6 | DataModule 客户端没注册镜像 | 客户端拿不到同步数据 | 两端用相同 Name/Path 注册 |
| 7 | DataModule 写逻辑/写 OnRep_* | 永远不会被调用 | 只声明字段 + GetReplicatedProperties；监听用 GetDataModifiedDelegate |
| 8 | 客户端 Initialize 读复制数据 | 数据未必到达（网络延迟） | AsyncIfThen 轮询等待，或订阅变更通知 |
| 9 | 写 PlayerEnter/BeginPlay 等 hook | 死代码，不报错但永不触发 | 4 个生命周期 hook + GMP 消息 |
| 10 | UMG 控件未勾 Is Variable | `self.控件名` 为 nil，BindProperty 静默失败 | 蓝图 Details 面板勾选 Is Variable |
| 11 | Delegate 闭包又传 Owner | 回调参数错位 | 闭包不传 Owner；成员方法才传 Owner |
| 12 | Async 的 Watched 传 Lua table | 崩溃 | Watched 只传有效 UObject（如 PlayerController） |
| 13 | 依赖全局模块 Initialize 顺序 | 跨模块访问 nil | 顺序未定义（不要依赖注册先后），跨模块逻辑放 PostInitialize |
| 14 | SetDataSource 在数据就绪前建立 | 静默失败，后续不同步 | 等 DataModule 就绪后再 `New()` VM |
| 15 | Path 里数字键没加方括号 | 监听不到数组元素变化 | number 键写 `[1]`（如 `Heroes.[1]`），普通段永远是 string 键 |

---

## 附录：API 速查

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/W0WlQimage.png)

### 全局库（不 require，直接用）

| 库 | 用途 |
|---|---|
| `UGCGameSystem` | 通用系统（UGCRequire / IsServer / GetLocalPlayerKey / GetLocalPlayerController / SetTimer） |
| `UGCScriptModuleManager` | ScriptModule 注册/获取 |
| `UGCDataModuleManager` | DataModule 注册/获取/字段变更 Delegate |
| `UGCUIManagerSystem` | MVVM 工厂与扩展注册（NewViewModel / NewView / NewItemView / NewCollectionBinder / RegisterConverter / RegisterWidgetUpdater） |
| `UGCDelegateUtility` | UGCCommonDelegate 创建（CreateCommonDelegate） |
| `UGCAsyncUtility` | 异步任务（AsyncIfThen / AsyncDefine / AsyncRun / Await 等） |
| `UGCGenericMessageSystem` | RemoteMessage + GMP 消息 |

### 核心 API

```lua
-- 注册
UGCDataModuleManager.RegisterDataModule({Name, Path, bReplicated})
UGCDataModuleManager.RegisterPlayerDataModule({Name, Path, bReplicated})
UGCScriptModuleManager.RegisterServerScriptModule({Name, Path, bEnableUpdate?})
UGCScriptModuleManager.RegisterClientScriptModule({Name, Path})
UGCScriptModuleManager.RegisterPlayerScriptModule({Name, Path})

-- 获取
UGCDataModuleManager.GetDataModule("Name")
UGCDataModuleManager.GetPlayerDataModule(PlayerKey, "Name")
UGCScriptModuleManager.GetScriptModule("Name")
UGCScriptModuleManager.GetPlayerScriptModule(PlayerKey, "Name")
UGCScriptModuleManager.GetLocalPlayerScriptModule("Name")   -- 仅客户端

-- 数据订阅（Path 规则：普通段=string 键，[数字]=number 键）
UGCDataModuleManager.GetDataModifiedDelegate(dataModule, "字段或.[1].路径"):Add(function(newVal, oldVal) end)

-- RPC（只传业务参数，不传模块名和 PC；接收端签名也只含业务参数，不注入 PlayerKey）
psm:C2S_Xxx(...业务参数)

-- MVVM：VM 由 ClientScriptModule 持有（原型:New(...) 创建、Get 方法提供、Finalize Destroy）
UGCUIManagerSystem.NewViewModel()  /  NewView()  /  NewItemView()  /  NewCollectionBinder()
PM:SetDataSource("Prop", "Data.Name 或 实例", "Field.[1].Path")
PM:SetComputeFunc("Prop", function() ... end)
VM:CreateCommand("Name", function(owner, ...) end):SetCanExecute(VM.Properties.bCanX)
VM:CreateCollection("Name")
VM.Commands.Name:Execute(...)          -- 业务直接执行
VM.Properties.X:AddListener(fn)        -- 手动监听（一般用 BindProperty 代替）
VM:Destroy()  -- 可覆写 OnDestroy() 清理额外资源

-- View 绑定（先 SetupViewModel）
self:BindProperty(widget, self.VMProperties.X, EUGCViewBindType.Text, EUGCMVVMConverterType.NumberToString)
self:BindProperty(widget, prop, EUGCViewBindType.Text, function(v) ... end)  -- 内联 Converter
self:BindCommand(widget, widget.OnClicked, self.VMCommands.X)   -- 第二参数传事件委托对象；第三参数也可是方法名字符串/函数
self:BindCollection(listWidget, self.VMCollections.X [, itemSetupFunc [, CustomBinderPrototype]])
self:SetupBindings({ {Widget=, Property=, BindType=, Converter=?}, ... })
self:CleanUp()   -- Destruct 中解除本 View 绑定

-- Collection（索引 1-based）
coll:Add/AddRange/Insert/Set/Remove/RemoveAt/Clear/Sort
coll:Get/Count/GetItems/Find/Filter
coll:AddListener(fn)   -- info.Action: Add/BatchAdd/Insert/Remove/Replace/Reset/Sort
coll:SetDataSource("Data.Name", "Array.Path", itemFactory?)
coll:SetAutoDestroyItems(true)

-- 预设枚举
EUGCViewBindType: Text/Visibility/Enabled/Color/Image/Progress/CheckBox/Slider/Switcher
EUGCMVVMConverterType: NumberToString/NumberToPercent/BoolToVisibility/BoolToHitTestInvisible/BoolToSelfHitTestInvisible/BoolToText
UGCUIManagerSystem.RegisterWidgetUpdater("CustomType", function(widget, value) end)
UGCUIManagerSystem.RegisterConverter("Name", function(value) ... end)

-- Delegate
UGCDelegateUtility.CreateCommonDelegate(EUGCCommonDelegateType.Normal/Sticky/Latched)

-- RemoteMessage
UGCGenericMessageSystem.SendServerMessage("Msg", ...)
UGCGenericMessageSystem.SendClientMessage("Msg", PlayerKey, ...)
UGCGenericMessageSystem.SendAllClientMessage("Msg", ...)
UGCGenericMessageSystem.ListenRemoteMessage("Msg", callback)
UGCGenericMessageSystem.UnListenRemoteMessage("Msg", callback)
UGCGenericMessageSystem.GetRemoteMessageHandle("Msg")  -- Handle 形式（反复收发时缓存）

-- GMP 消息
UGCGenericMessageSystem.ListenGlobalMessage(self, "UGC.Player.PlayerEnter", self, fn)

-- 异步
UGCAsyncUtility.AsyncIfThen(condFn, thenFn, {Interval, Timeout, Watched})
UGCAsyncUtility.AsyncDefine(fn)  /  AsyncRun(pf, opts)  /  Await(pf)
UGCGameSystem.SetTimer(self, fn, seconds, isLooping)
```

---
