---
title: "UGCAsyncUtility_开发者使用说明"
path_hash: "d-XVucAz"
category: "wiki"
breadcrumb: "进阶内容 / UGCAsyncUtility_开发者使用说明"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=d-XVucAz"
---

# UGCAsyncUtility_开发者使用说明

`UGCAsyncUtility`是 UGC Lua 侧由框架自动加载的全局异步任务库（无需`require`），建立在底层异步任务对象 `UGCPromiseFuture` 之上，用接近同步代码的控制流组织异步流程，并提供并发、超时、取消、事件与回调桥接、条件轮询等配套能力。它适用于**异步读表、等待界面打开、等待玩家或对象初始化就绪、多资源并发加载、局部超时兜底**等场景，使多步异步逻辑以线性顺序书写，避免嵌套回调与手工维护定时器。

---

## 一、能力模型与接口选型

### 1.1 两层结构与任务对象

RAF 的异步能力分为两层：`UGCPromiseFuture` 是底层异步任务对象，承载执行过程、完成结果、错误与取消状态，并可通过 `Prerequisite` 声明依赖组成任务图；`Async` 是 `UGCAsyncUtility` 提供的上层编排方式，把依赖关系转换为线性的控制流，并在此基础上补充并发、超时、事件转换与轮询能力。

`UGCAsyncUtility.AsyncDefine(Fn)` 返回一个 `UGCAsyncFunction`；调用该异步函数后返回的是标准 `UGCPromiseFuture`，而非 Async 专用的另一种任务类型。因此该返回值仍可通过 `:Then`、`:Else`、`:AddPrerequisites`、`:Cancel` 等接口操作，也可直接传给要求 `UGCPromiseFuture` 的 API；已有 UGCAPI 返回的 `UGCPromiseFuture` 同样可以直接交给 `Await` 等待。两层使用同一种任务对象，可互操作。

> 由 `AsyncDefine` 调用产生的 `UGCPromiseFuture` 不会自行推进：顶层任务必须交给 `UGCAsyncUtility.AsyncRun`，嵌套任务必须被 `Await`、`AwaitAll` 或其他等待 API 消费。资源加载类 UGCAPI 若已返回 `UGCPromiseFuture`，直接等待该返回值即可，不需要再套一层 `AsyncDefine`。

### 1.2 按需求选择接口

以下两类能力可覆盖日常玩法开发中的大部分异步场景：多步流程、并发加载、局部超时、事件或传统回调适配使用 `Async / Await`；仅等待一个条件成立并执行一次动作使用 `AsyncIfThen` / `AsyncIfThenElse`。

| 需求 | 推荐写法 |
| --- | --- |
| 多步异步串行（读表、让帧、打开 UI） | `AsyncDefine` + `Await` / `AwaitSafe` + `AsyncRun` |
| 为单个等待点设置超时并降级处理 | `WaitFor` / `WaitForSafe` |
| 并发发起多个任务，全部成功才继续 | `AwaitAll` |
| 并发发起多个任务，允许个别失败（等待全部结束后按每项 `Ok` 字段处理） | `AwaitAllSettled` |
| 多个方案并发，采用最先成功者的下标与结果并取消其余方案 | `AwaitAny` |
| 等待事件委托触发一次 | `AsyncFromEvent` + `Await` / `WaitForSafe` |
| 将末参为回调函数的传统接口转换为可等待任务 | `AsyncFromCallback` + `Await` / `AwaitAll` |
| 仅轮询等待某条件满足后执行一次动作 | `AsyncIfThen`（条件满足时执行）或 `AsyncIfThenElse`（超时或取消时亦执行兜底） |
| 等待本身即返回异步任务的官方接口（如 `UGCUIManagerSystem.Open`） | 在 `AsyncDefine` 内直接 `Await` / `AwaitSafe` |

---

## 二、多步流程与并发：Async / Await

### 2.1 基本流程

`AsyncDefine` 相当于定义一份异步流程函数，完整起手式分为四步：

1. 用 `UGCAsyncUtility.AsyncDefine(Fn)` 包裹异步流程函数，得到 `UGCAsyncFunction`；
2. 调用该异步函数，得到一个尚未启动的 `UGCPromiseFuture`；
3. 在第 1 步定义的函数体中用 `Await` / `WaitFor` 等待子任务结果，或用 `AsyncSleep` 暂停；
4. 最外层用 `UGCAsyncUtility.AsyncRun(Task, Opts)` 启动执行。

> 若某异步函数在另一个异步函数内被 `Await` / `AwaitAll` 等待，它会随外层任务一并驱动，无需再调用 `AsyncRun`。

### 2.2 生命周期、超时与手动取消

`UGCAsyncUtility.AsyncRun(Task, Opts)` 的第二个参数 `Opts`（`UGCAsyncOptions`）控制任务的停止条件与推进频率：

| 字段 | 类型 | 默认值 | 说明与注意点 |
| --- | --- | --- | --- |
| `Watched` | `UObject` | `nil` | 绑定一个 UE 对象（如本地 `PlayerController`、当前 `Actor` 或 UI 控件）。该对象被销毁或失效时，整个任务树自动取消。仅可传有效 `UObject`，不能传普通 Lua table |
| `Interval` | `number` | `0` | 推进或检查间隔（秒）；`0` 表示每帧推进一次 |
| `Timeout` | `number` | `nil` | 整个外层任务的总超时时间（秒）；超时后自动取消整个任务树 |

`AsyncRun` 的 `Timeout` 是顶层任务的总超时，`WaitFor` 是某个等待点的局部超时，两者可同时使用。任务未绑定 `Watched`（例如全局逻辑传 `nil`），或页面关闭、玩法切状态需提前打断时，可保存 `AsyncRun` 返回的任务句柄，在退出时调用 `:Cancel()`：

```lua
-- 启动任务并保存句柄
self.MyFlowTask = UGCAsyncUtility.AsyncRun(
    MyAsyncFlow(self),
    {
        -- 客户端 UI/玩家流程可绑定本地 PlayerController（注意该接口仅客户端可用）
        Watched = UGCGameSystem.GetLocalPlayerController(),
        Interval = 0,
        Timeout = 15,
    }
)

-- 业务提前结束或状态切换时手动取消
if self.MyFlowTask then
    self.MyFlowTask:Cancel()
    self.MyFlowTask = nil
end
```

> 不需要对象生命周期绑定时可以不传 `Watched`，但应配置 `Timeout` 防止无限等待，并在业务退出时手动取消。

### 2.3 实战示例

**示例 1：串行流程、单点超时降级与等待官方异步接口**

以下组合演示：先读表（最多等 5 秒，超时改用默认配置），再让出一帧，最后打开官方 UI 并等待打开结果。

```lua
local function GetDefaultShopConfig()
    return { DefaultMode = true }
end

-- 1. 定义异步流程
local OpenShopFlow = UGCAsyncUtility.AsyncDefine(function(self, UIKey)
    -- 步骤一：把带回调的 UGCGameSystem.AsyncGetTableData 转成可等待任务，并设 5 秒单点超时
    local OkCfg, ConfigOrErr = UGCAsyncUtility.WaitForSafe(
        UGCAsyncUtility.AsyncFromCallback(UGCGameSystem.AsyncGetTableData, "CSV/ShopConfig"),
        5
    )

    local ShopConfig = ConfigOrErr
    if not OkCfg then
        if ConfigOrErr == UGCAsyncUtility.AsyncErrorType.Timeout then
            ugcprint("读取商店配置表超时，改用本地默认配置")
            ShopConfig = GetDefaultShopConfig()
        else
            ugcprint("读取商店配置表异常，原因:", ConfigOrErr)
            return nil
        end
    elseif ShopConfig == nil then
        ugcprint("未找到商店配置表，改用本地默认配置")
        ShopConfig = GetDefaultShopConfig()
    end

    -- 步骤二：让出一帧，避免在同一帧内既读表又创建复杂 UI 造成卡顿
    UGCAsyncUtility.AsyncSleep(0)

    -- 步骤三：UGCUIManagerSystem.Open 本身已返回启动好的异步任务，直接 AwaitSafe 等待即可
    local OkUI, WidgetOrErr = UGCAsyncUtility.AwaitSafe(
        UGCUIManagerSystem.Open(UIKey, ShopConfig)
    )
    if not OkUI or WidgetOrErr == nil then
        ugcprint("打开商店界面失败:", WidgetOrErr)
        return nil
    end

    return WidgetOrErr
end)

-- 2. 外层启动：绑定本地 PlayerController，总超时 15 秒
self.ShopFlowTask = UGCAsyncUtility.AsyncRun(
    OpenShopFlow(self, "UIShopMain"),
    {
        Watched = UGCGameSystem.GetLocalPlayerController(),
        Interval = 0,
        Timeout = 15,
    }
)
```

**示例 2：并发加载（全必需 `AwaitAll` 与允许部分失败 `AwaitAllSettled`）**

多份数据或资源互不依赖时，并发加载可明显缩短等待时间：

- 全必需：用 `AwaitAll`，任一项失败或取消则整体抛错中断；返回的每项结果都是一个表，取第一个返回值需写 `Results[i][1]`；
- 允许部分失败：用 `AwaitAllSettled`，永不抛错，收齐全部结果后按 `Ok` 判断。

```lua
-- 假设 LoadOptionalVoiceAsync / LoadOptionalEffectAsync 为通过 AsyncDefine 封装的可选异步函数
local PrepareStageAsync = UGCAsyncUtility.AsyncDefine(function()
    -- 1. 必需项：两张配置表必须都读成功，用 pcall 接住可能的失败
    local OkReq, ResOrErr = pcall(UGCAsyncUtility.AwaitAll, {
        UGCAsyncUtility.AsyncFromCallback(UGCGameSystem.AsyncGetTableData, "CSV/ItemTable"),
        UGCAsyncUtility.AsyncFromCallback(UGCGameSystem.AsyncGetTableData, "CSV/RuleTable"),
    })
    if not OkReq then
        -- 失败时 ResOrErr 是一个表：{ Err = 错误原因, Index = 失败任务下标, Values = 返回值表 }
        ugcprint("必需配置表加载失败，第", ResOrErr.Index, "项，原因:", ResOrErr.Err)
        return false
    end

    local ItemTable = ResOrErr[1][1]
    local RuleTable = ResOrErr[2][1]

    -- 2. 可选项：语音或特效加载失败也不阻断进入玩法
    local OptionalResults = UGCAsyncUtility.AwaitAllSettled({
        LoadOptionalVoiceAsync(),
        LoadOptionalEffectAsync(),
    })

    local VoiceAsset = OptionalResults[1].Ok and OptionalResults[1].Values[1] or nil
    local EffectAsset = OptionalResults[2].Ok and OptionalResults[2].Values[1] or nil

    ugcprint("准备完成:", ItemTable ~= nil, RuleTable ~= nil, VoiceAsset ~= nil, EffectAsset ~= nil)
    return true
end)

UGCAsyncUtility.AsyncRun(PrepareStageAsync(), {
    Watched = UGCGameSystem.GetLocalPlayerController(),
    Interval = 0,
    Timeout = 10,
})
```

**示例 3：事件等待、回调桥接与竞速**

需要等待委托广播一次或多路并发取最快结果时，可组合 `AsyncFromEvent`、`AsyncFromCallback` 与 `AwaitAny`：

```lua
-- 等待某事件触发，或到点自动走备用逻辑
local WaitReadyOrFallback = UGCAsyncUtility.AsyncDefine(function(OnReadyDelegate, TablePath)
    -- 1. 把支持 Add/Remove 的事件委托转成异步任务（触发一次后会自动 Remove 解绑）
    local EventTask = UGCAsyncUtility.AsyncFromEvent(OnReadyDelegate)

    -- 2. 竞速：要么等事件触发，要么等一个 5 秒保底定时任务先完成
    local TimeoutFallbackTask = UGCAsyncUtility.AsyncDefine(function()
        UGCAsyncUtility.AsyncSleep(5)
        return "Fallback"
    end)()

    -- 谁先完成就返回谁的下标和结果，另一个未完成任务会被自动 Cancel
    local WinnerIndex, FirstValue = UGCAsyncUtility.AwaitAny({
        EventTask,
        TimeoutFallbackTask,
    })

    if WinnerIndex == 2 then
        ugcprint("事件 5 秒内未触发，走保底分支:", FirstValue)
    else
        ugcprint("事件触发，参数:", FirstValue)
    end

    -- 3. 接着用 AsyncFromCallback 读取配置表
    local OkTable, TableData = UGCAsyncUtility.AwaitSafe(
        UGCAsyncUtility.AsyncFromCallback(UGCGameSystem.AsyncGetTableData, TablePath)
    )
    return OkTable and TableData or nil
end)
```

> `AsyncFromCallback` 会把内部生成的回调函数拼在传入参数的最后。像 `UGCGameSystem.AsyncGetTableData(TablePath, CallBack, CallBack_self)` 这种最后一个 `CallBack_self` 可省略的接口，直接写 `AsyncFromCallback(UGCGameSystem.AsyncGetTableData, "CSV/ItemTable")` 即可对齐。

### 2.4 错误处理与错误类型

等待类 API 分为直接抛错版与安全返回版（带 `Safe` 后缀），按场景选择：

| 写法 | 失败时的表现 | 适合场景 |
| --- | --- | --- |
| `Await` / `WaitFor` | 直接抛出 Lua error，中断当前流程 | 不逐步写 `if not Ok`，由外层 `pcall` 统一兜底 |
| `AwaitSafe` / `WaitForSafe` | 不抛错，返回 `(false, Err)` | 某一步超时或失败后需就地换默认配置、重连或跳过 |

失败时的 `Err` 可通过 `UGCAsyncUtility.AsyncErrorType` 区分原因：

- `UGCAsyncUtility.AsyncErrorType.Cancelled`（值为 `"AsyncTaskCancelled"`）：任务被主动 `:Cancel()`、绑定的 `Watched` 对象失效，或触发外层 `AsyncRun` 的总 `Timeout`；
- `UGCAsyncUtility.AsyncErrorType.Timeout`（值为 `"AsyncTaskTimeout"`）：由 `WaitFor` / `WaitForSafe` 的单点超时触发（任务先被外部取消时保留 `Cancelled`，不覆盖为 `Timeout`）；
- **业务报错**：异步函数内部调用 `error(...)` 时，原始错误值原样传给调用方捕获。

---

## 三、单点条件等待：AsyncIfThen / AsyncIfThenElse

需求仅为止步于某个条件成立并执行一次动作（如等待某玩家控制器出现、等待初始化标志变为 `true`）时，无需编写 `AsyncDefine`，使用轮询快捷接口更为直接。与 `AsyncDefine` 的关键区别是：这两个接口调用后立即自动启动，不需要再传给 `AsyncRun`，返回值即任务句柄，保存后可随时 `:Cancel()`。

- `AsyncIfThen(IfFn, ThenFn, Opts?)`：按 `Opts.Interval` 轮询 `IfFn()`，条件为真时执行 `ThenFn()`；超时或取消则静默结束；
- `AsyncIfThenElse(IfFn, ThenFn, ElseFn, Opts?)`：同上，但超时或取消时执行 `ElseFn()` 做提示或兜底。

**示例：等待指定玩家的 PlayerController 就绪（带缓存与超时兜底）**

```lua
local CachedPC = nil

self.WaitPCTask = UGCAsyncUtility.AsyncIfThenElse(
    function()
        CachedPC = UGCGameSystem.GetPlayerControllerByPlayerKey(PlayerKey)
        return CachedPC ~= nil
    end,
    function()
        OnPlayerControllerReady(CachedPC)
    end,
    function()
        ugcprint("等待 PlayerController 超时或任务已被取消")
    end,
    {
        -- Watched 需传有效 UE 对象：客户端可传本地 PlayerController 或当前 UI，
        -- 服务端可传当前 Actor 或 UGCGameSystem.GameMode；没有合适对象可省略
        Watched = OwnerActor,
        Interval = 0.1,
        Timeout = 5,
    }
)

-- 如业务提前关闭，可随时取消未完成的轮询：
-- if self.WaitPCTask then self.WaitPCTask:Cancel() end
```

---

## 四、核心 API 速查

### 4.1 任务定义与运行

| API 签名 | 启动方式 | 返回值 | 用途与注意点 |
| --- | --- | --- | --- |
| `UGCAsyncUtility.AsyncDefine(Fn)` | 不适用（生成模板） | `UGCAsyncFunction` | 定义异步函数；调用它返回未启动的 `UGCPromiseFuture`，还需 `AsyncRun` 或被 `Await` 才会执行 |
| `UGCAsyncUtility.AsyncRun(Task, Opts?)` | 是 | `UGCPromiseFuture` | 启动最外层任务。`Opts` 为可选 `{ Watched, Interval, Timeout }`，默认 `Interval = 0`（每帧）、不绑对象、不设超时；重复启动已运行或已完成任务会静默跳过 |
| `UGCAsyncUtility.AsyncSleep(Seconds)` | 协程内生效 | 无 | 暂停指定秒数；`Seconds <= 0`（如 `0`）表示让出一次执行机会。只能在 `AsyncDefine` 内使用 |
| `UGCAsyncUtility.AsyncSelf()`（进阶） | 协程内生效 | `UGCPromiseFuture` | 只能在 `AsyncDefine` 内调用，获取当前正在执行的任务句柄，用于需要手动 `:Cancel()` 等高级控制场景 |

### 4.2 等待与并发

以下接口均只能在 `AsyncDefine` 函数体内调用。

| API 签名 | 启动方式 | 返回值 | 用途与注意点 |
| --- | --- | --- | --- |
| `UGCAsyncUtility.Await(Task)` | 自动消费未启动任务 | `Task` 的所有返回值 | 等待完成并取返回值；被取消抛 `AsyncErrorType.Cancelled`，业务报错原样重抛 |
| `UGCAsyncUtility.AwaitSafe(Task)` | 自动消费未启动任务 | `Ok, ...Values` 或 `false, Err` | `Await` 的不抛错版本，适合单步就地处理失败 |
| `UGCAsyncUtility.WaitFor(Task, Seconds)` | 自动消费未启动任务 | `Task` 的所有返回值 | 为单个等待点设置超时秒数；超时会取消 `Task` 并抛 `AsyncErrorType.Timeout` |
| `UGCAsyncUtility.WaitForSafe(Task, Seconds)` | 自动消费未启动任务 | `Ok, ...Values` 或 `false, Err` | `WaitFor` 的不抛错版本；先被外部取消时保留 `Cancelled` |
| `UGCAsyncUtility.AwaitAll(Tasks)` | 自动消费未启动任务 | `{ {任务1返回值...}, {任务2返回值...} }` | 并发等全部成功；传空表返回 `{}`；任一项失败抛表 `{ Err, Index, Values }` |
| `UGCAsyncUtility.AwaitAllSettled(Tasks)` | 自动消费未启动任务 | `{ Ok, Values, Err? }[]` | 并发等全部结束且永不抛错；成功项 `{ Ok = true, Values = {...} }`，失败项 `{ Ok = false, Err = ..., Values = {...} }`；空表返回 `{}` |
| `UGCAsyncUtility.AwaitAny(Tasks)` | 自动消费未启动任务 | `WinnerIndex, ...Values` | 并发竞速，最先成功者胜出并返回下标及返回值，其余任务自动 `:Cancel()`；`Tasks` 必须非空；全失败抛 `AsyncErrorType.Cancelled` |

### 4.3 事件、回调桥接与单点轮询

| API 签名 | 启动方式 | 返回值 | 用途与注意点 |
| --- | --- | --- | --- |
| `UGCAsyncUtility.AsyncFromEvent(EventDelegate)` | 否（未启动） | `UGCPromiseFuture` | 把支持 `Add` / `Remove` 的事件委托（如 `UGCCommonDelegate`）包成一次性任务，触发一次后自动解绑并带回参数；需 `Await*` 或 `AsyncRun` |
| `UGCAsyncUtility.AsyncFromCallback(Fn, ...)` | 否（未启动） | `UGCPromiseFuture` | 把末参为 callback 的传统函数包成任务，前置参数原样透传；需 `Await*` 或 `AsyncRun` |
| `UGCAsyncUtility.AsyncIfThen(IfFn, ThenFn, Opts?)` | 是 | `UGCPromiseFuture` | 按 `Opts.Interval`（默认每帧）轮询 `IfFn()`，为真时执行 `ThenFn()`；超时或取消静默结束。不要再套 `AsyncRun` |
| `UGCAsyncUtility.AsyncIfThenElse(IfFn, ThenFn, ElseFn, Opts?)` | 是 | `UGCPromiseFuture` | 与 `AsyncIfThen` 相同，但超时或取消时执行 `ElseFn()` 兜底。不要再套 `AsyncRun` |

---

## 五、已有写法与迁移参考


维护已有工程时，可以按原代码的用途选择替代写法。迁移时要检查原有回调的触发时机，以及失败或超时后的处理。

| 已有写法 | 适用场景 | 迁移写法 |
| -- | -- | -- |
| `UGCAsyncUtility.AsyncCall` | 轮询某个条件，条件满足后执行一次操作 | 使用 `AsyncIfThen`。超时或取消时也需要执行回调，可用 `AsyncIfThenElse` |
| 直接使用 `UGCAsyncUtility.CreatePromiseFuture` 编排流程 | 创建任务、设置任务依赖或注册完成回调 | 多步玩法流程可用 `AsyncDefine` 定义，在异步函数中用 `Await` 等待，并通过 `AsyncRun` 启动 |
| `NewSequenceList` / `InsertItemIntoSequenceList` / `ActivateSequenceList` | 按顺序等待多个条件并执行对应操作 | 各步骤已有可等待任务时，可以在 `AsyncDefine` 中按顺序用 `Await` 等待。某一步需要单独超时并处理结果时，可用 `WaitForSafe` |
| `UGCAsyncUtility.AsyncLoadSomething` | 批量加载表格或其他资源 | 用 `AsyncFromCallback` 将回调式接口转成任务，再用 `AwaitAll` 等待整批结果。原流程有逐项回调时，在对应任务中保留 |

**迁移示例：批量异步读表（`AsyncLoadSomething` → `AsyncFromCallback` + `AwaitAll`）**

```lua
-- 迁移前：使用 AsyncLoadSomething 批量加载（逐个串行加载，超时 20 秒写死，失败无通知）
UGCAsyncUtility.AsyncLoadSomething(
    UGCGameSystem.AsyncGetTableData,
    {
        { "CSV/ItemTable", OnItemTableLoaded, nil },
        { "CSV/ShopTable", OnShopTableLoaded, nil },
    },
    function(LoadedTables)
        OnAllTablesLoaded(LoadedTables[1], LoadedTables[2])
    end
)
```

```lua
-- 迁移后：使用 AsyncFromCallback + AwaitAll（并发读取，按原顺序拿结果，可控超时与报错）
local LoadAllTablesAsync = UGCAsyncUtility.AsyncDefine(function()
    local Ok, ResOrErr = pcall(UGCAsyncUtility.AwaitAll, {
        UGCAsyncUtility.AsyncFromCallback(UGCGameSystem.AsyncGetTableData, "CSV/ItemTable"),
        UGCAsyncUtility.AsyncFromCallback(UGCGameSystem.AsyncGetTableData, "CSV/ShopTable"),
    })
    if not Ok then
        ugcprint("配表加载失败，第", ResOrErr.Index, "项，原因:", ResOrErr.Err)
        return
    end

    OnAllTablesLoaded(ResOrErr[1][1], ResOrErr[2][1])
end)

self.LoadTablesTask = UGCAsyncUtility.AsyncRun(LoadAllTablesAsync(), {
    Watched = UGCGameSystem.GetLocalPlayerController(),
    Interval = 0,
    Timeout = 10,
})
```

---

## 六、注意事项

1. **只定义却未启动**：`AsyncDefine(...)()`、`AsyncFromEvent`、`AsyncFromCallback` 返回的都是未启动任务；外层不调用 `AsyncRun`、异步函数内也不用 `Await*` / `WaitFor*` 消费时，任务永远不会运行。反之，`AsyncIfThen` / `AsyncIfThenElse` 以及 `UGCUIManagerSystem.Open` 返回的是已启动任务，不需要再套 `AsyncRun`。
2. **`Watched` 传入普通 Lua table**：`Watched` 仅接受有效 UE `UObject`（如 `Actor`、`PlayerController`、UI 控件）；传纯 Lua 表不会在对象销毁时自动取消。无合适 UE 对象可省略 `Watched`，但应配置 `Timeout` 并在业务退出时手动调用 `:Cancel()`。
3. **在普通函数中直接调用等待类接口**：`Await*`、`WaitFor*`、`AsyncSleep` 与 `AsyncSelf` 只能在 `UGCAsyncUtility.AsyncDefine` 包裹的函数体内调用，在外部直接调用会立即报错。
4. **设置较大 `Interval` 却依赖 `AsyncSleep(0)` 让出一帧**：内部计时与让帧都依赖外层 `Opts.Interval` 的唤醒频率。要求帧级精度或短超时（如 `WaitFor` 精确计时、`AsyncSleep(0)` 让一帧）时，外层 `Opts.Interval` 请保持默认的 `0`。
5. **`AwaitAll` 取单个返回值时漏一层下标**：每个子任务可能返回多个值，`AwaitAll` 会将每项结果打包成数组；即使子任务只返回一个值，也要写 `Results[1][1]`，而非 `Results[1]`。
6. **把多处共用的任务放入 `AwaitAny`**：只要有一个任务先成功，`AwaitAny` 就立即把其余未完成任务全部 `:Cancel()`。若某任务还被其他模块同时等待，不要放入 `AwaitAny`，以免影响其他消费者。

---
