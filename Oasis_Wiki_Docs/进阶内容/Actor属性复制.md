---
title: "Actor属性复制"
path_hash: "mM_eq7bJ"
category: "wiki"
breadcrumb: "进阶内容 / Actor属性复制"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=mM_eq7bJ"
---

# Actor属性复制

绿洲启元基于 UE4 引擎的网络同步体系下，同一个 Actor 在 DS 与多个 Client 上各存在一份；**复制属性**就是 DS 把 Actor 上的数据"推"给 Client 的机制。本文档面向 UGC Lua 开发者，系统介绍四种复制属性类型（`Lifetime` / `RepOnce` / `InitialOnlyList` / `Blacklist`）的声明方式、触发 API 与典型场景，作为 [网络同步系统介绍](#/wiki?h=HCf5tKhn) 中"属性同步"一节的实操补充。


<br>

---

## 一、什么是复制属性

在多人游戏中，同一个 Actor 在 **DS** 和 **多个 Client** 上各存在一份。**复制属性**就是 DS 把 Actor 上的数据"推"给 Client 的机制。整体流向：

> DS 修改属性 → 触发同步 → Client 收到新值 → Client 逻辑使用新值

UGC 玩法中常见的需要复制的属性：玩家血量/积分/状态、机关开关、任务进度、阶段切换、排行榜数据。

> **基础概念**请参见 [绿洲启元玩法开发框架介绍](#/wiki?h=PjwNIgp0) 中"DS & Client"一节；本词条聚焦 Lua 侧的声明与触发 API。

<br>

---

## 二、四种复制属性类型

| 类型 | 同步行为 | 典型用途 |
|---|---|---|
| **`Lifetime`** | DS 每次复制时自动比对，有变化就同步 | 高频变化的属性（坐标、状态） |
| **`RepOnce`** | 修改后需主动调用 `DOREPONCE`，下次复制时才比对 | 绝大多数普通属性（**推荐默认使用**） |
| **`InitialOnlyList`** | 首次复制到 Client 时写入初始包，之后不再同步 | 配置类、只在 Actor 出现时需要一次的属性 |
| **`Blacklist`** | 直接禁用差异比对和复制 | 确认不需要同步的属性 |

> **UGC 开发者最常用的是 `RepOnce`**。90% 以上的复制属性变化频率都很低，用 `RepOnce` 能显著降低 DS 开销。

<br>

### 速查：四种类型在 Lua 中的使用形式

核心区别：**声明在哪个函数 + 是否需要主动调用 `DOREPONCE`**。

| 类型 | 声明函数 | 触发方式 | 是否需要 `DOREPONCE` |
|---|---|---|---|
| **`Lifetime`** | `GetReplicatedProperties` | 自动 | ❌ 不需要 |
| **`RepOnce`** | `GetReplicatedProperties`（常配 `Lazy`） | `DOREPONCE` | ✅ 需要 |
| **`InitialOnlyList`** | `GetInitialOnlyListReplicatedProps` | 自动（首次复制时） | ❌ 不需要 |
| **`Blacklist`** | `GetBlackListReplicatedProps` | — | ❌ 永远不复制 |

<br>

#### 1. `Lifetime`（自动同步）

```lua
function MyActor:GetReplicatedProperties()
    return "Health"                       -- 默认 Auto，即 Lifetime
end

function MyActor:TakeDamage(Dmg)
    self.Health = self.Health - Dmg       -- 改值即可，引擎自动比对
end
```


<br>

#### 2. `RepOnce`（按需同步，最常用）

```lua
function MyActor:GetReplicatedProperties()
    return {"CurrentPhase", "Lazy"}       -- 配 Lazy 一起用
end

function MyActor:ChangePhase(NewPhase)
    self.CurrentPhase = NewPhase
    DOREPONCE(self, "CurrentPhase")       -- 不调 Client 收不到
end
```

> 如果属性是 C++/蓝图预声明的（非 Lua 声明），不需要 `GetReplicatedProperties`，直接用 `DOREPONCE_NATIVE(self, "isFoodAdded")`。


<br>

#### 3. `InitialOnlyList`（首次复制专用）

```lua
function MyActor:GetInitialOnlyListReplicatedProps()
    return "LevelID", "Difficulty", "MaxPlayers"
end

function MyActor:ReceiveBeginPlay()
    self.LevelID = 101
    self.Difficulty = 0.8
    self.MaxPlayers = 32                  -- Client 首次看到 Actor 时自动收到，之后不再同步
end
```

<br>

#### 4. `Blacklist`（禁用同步）

```lua
function MyActor:GetBlackListReplicatedProps()
    return "bTearOff", "bCanBeDamaged"    -- 通常是继承自父类、但用不到的属性
end
```

<br>

### Condition 参数

`GetReplicatedProperties` 第三个参数可指定复制条件，常用 `OwnerOnly`（只同步给 Owner Client）：

```lua
function MyActor:GetReplicatedProperties()
    return
        "a",                              -- 默认 Auto
        {"b", "Auto"},                    -- 显式 Auto
        {"c", "Lazy"},                    -- Lazy
        {"d", "Lazy", "OwnerOnly"}        -- Lazy + 只给 Owner 同步
end
```

<br>

### 两个触发 API 对比

| 接口 | 适用属性 | 是否需要 `GetReplicatedProperties` |
|---|---|---|
| `DOREPONCE(self, name)` | Lua 声明的属性 | 是 |
| `DOREPONCE_NATIVE(self, name)` | C++/蓝图预声明的属性 | 否 |

> **口诀**：Lua 自己的属性用 `DOREPONCE`，引擎给的属性用 `DOREPONCE_NATIVE`。

<br>

### 一句话总结

> **自动同步** → `GetReplicatedProperties` + 不调用 `DOREPONCE`
> **按需同步** → `GetReplicatedProperties` + 改值后 `DOREPONCE`
> **一次性下发** → `GetInitialOnlyListReplicatedProps` + `BeginPlay` 里设值
> **禁用属性** → `GetBlackListReplicatedProps` 列出属性名

<br>

---

## 三、如何选择：决策指南

<img src="https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/Ycckzreplication_decision_flowchart_v1.png" width = "500">

<br>

不确定就先用 **`RepOnce`** —— 开销最小，触发时机最可控。

<br>

### 场景对照表

| 场景 | 推荐类型 | 原因 |
|---|---|---|
| 游戏阶段切换 | `RepOnce` | 阶段性变化，频率低 |
| 玩家血量 | `Lifetime` | 每帧变化 |
| 玩家积分、击杀数 | `RepOnce` | 离散事件触发 |
| 关卡一次性配置 | `InitialOnlyList` | 只关心首次值 |
| 内置但用不到的属性 | `Blacklist` | 减少无谓复制 |
| 任务进度数组 | `RepOnce` + `Lazy` | 多数时间不变，按需触发 |

<br>

---

## 四、实战案例

### 案例 1：游戏阶段切换（`RepOnce`）

```lua
function UGCGameMode:GetReplicatedProperties()
    return {"CurrentPhase", "Lazy"}
end

function UGCGameMode:ChangePhase(NewPhase)
    self.CurrentPhase = NewPhase
    DOREPONCE(self, "CurrentPhase")
end
```

<br>

### 案例 2：玩家血量（`Lifetime`）

```lua
function UGCPlayerPawn:GetReplicatedProperties()
    return "Health"
end

function UGCPlayerPawn:TakeDamage(Damage)
    self.Health = self.Health - Damage     -- 无需 DOREPONCE
end
```

<br>

### 案例 3：关卡配置下发（`InitialOnlyList`）

```lua
function LevelActor:GetInitialOnlyListReplicatedProps()
    return "LevelID", "Difficulty", "RecommendedPlayers"
end

function LevelActor:ReceiveBeginPlay()
    self.LevelID = self:GetCurrentLevelID()
    self.Difficulty = GameConfig.GetDifficulty()
    self.RecommendedPlayers = GameConfig.GetRecommendedPlayers()
end
```

<br>

### 案例 4：`Lazy` 列表按需同步

```lua
function EscapePlayerController:GetReplicatedProperties()
    return "EscapeCoin", "KillNums", "KillPlayerNums", {"DebugSpeLimitItemArray", "Lazy"}
end

function EscapePlayerController:GMDebugSpeDropItem()
    if self:HasAuthority() then
        local GameMode = GameplayStatics.GetGameMode(self)
        if GameMode and GameMode.EscapeItemLimit then
            self.DebugSpeLimitItemArray = ToTable_Dev(GameMode.EscapeItemLimit:GetItemListArray())
            DOREPONCE(self, "DebugSpeLimitItemArray")
        end
    end
end
```

<br>

### 案例 5：同步 C++ 预声明属性

```lua
function BTF_GameMode:InitStartSpot(StartSpot, NewPlayer)
    local PlayerState = NewPlayer.PlayerState
    PlayerState.LiveState = ExtraPlayerLiveState.InDefault
    DOREPONCE_NATIVE(PlayerState, "LiveState")    -- 属性来自 C++，用 _NATIVE
end
```

<br>

### 案例 6：禁用冗余属性（`Blacklist`）

```lua
function MyActor:GetBlackListReplicatedProps()
    return "bTearOff", "bCanBeDamaged"
end
```

<br>

---

## 五、常见问题

**Q1：4 种类型可以混用吗？**
可以，每个属性独立声明。如 `return "Health", {"Inventory", "Lazy"}`。

<br>

**Q2：连续多次调用 `DOREPONCE` 有问题吗？**
没有，幂等。但无意义的重复应避免。

<br>

**Q3：调用 `DOREPONCE` 后 Client 什么时候收到？**
下次网络复制时，取决于 Actor 复制频率和 DS 负载。需要立即触发可加 `ForceNetUpdate()`

<br>

**Q4：Client 能直接修改复制属性吗？**
不能，Client 修改不会回传 DS。要让 DS 感知，用 RPC（参考 [网络同步系统介绍](#/wiki?h=HCf5tKhn) 中"RPC"一节）。

<br>

**Q5：怎么判断属性是 Lua 声明还是 C++/蓝图预声明？**
在 `GetReplicatedProperties` 里的 → Lua 声明，用 `DOREPONCE`；不在但 Actor 上有 `UPROPERTY(Replicated)` 标记的 → 引擎预声明，用 `DOREPONCE_NATIVE`。

<br>

**Q6：`Lazy` 属性忘了调 `DOREPONCE` 会怎样？**
Client 永远收不到变化（除 Actor 首次出现的初始值）。这是"Client 没看到新值"最常见的根因。

<br>

---

## 六、最佳实践

1. **默认用 `RepOnce`（`Lazy`）**——除非高频变化或一次性配置。
2. **`DOREPONCE` 紧跟修改之后**——避免中间出错导致"改值了但忘了同步"。
3. **不要在 Client 调用 `DOREPONCE`**——同步是 DS 主动推，Client 调用无效。
4. **慎用 `InitialOnlyList`**——只对"首次出现时"的 Client 有效，后加入的 Client 收不到。UGC 玩法大部分场景用 `RepOnce` 更安全。
5. **`Blacklist` 只用于明确不用的属性**——误标会导致"Client 没收到"难排查。

<br>

---

## 注意事项

- 复制属性的 `OnRep_变量名()` 回调**无法保证顺序**，存在强依赖的属性应合并到同一 Lua Table 中一起同步（详见 [网络同步系统介绍](#/wiki?h=HCf5tKhn) "属性同步 - 注意事项"）。
- 同一帧内多次修改同一个属性，**只有最后一次值会被同步**，中间的修改会丢失。
- 修改后必须主动调用 `DOREPONCE` / `DOREPONCE_NATIVE` 才会触发同步，**仅赋值不会同步**。
- 复制方向固定是 **DS → Client**，Client 上的修改不会回传 DS；如需 Client → DS 通信请使用 RPC。
- "属性是否需要复制"应以业务需求判断，**默认原则是"不需要就不声明"**，避免无谓的 DS 开销。

<br>

---

## 接口索引


| 接口 | 用途 |
|---|---|
| `GetReplicatedProperties` | 声明 `Lifetime` / `RepOnce`(`Lazy`) 属性 |
| `GetInitialOnlyListReplicatedProps` | 声明 `InitialOnlyList` 属性 |
| `GetBlackListReplicatedProps` | 声明禁用属性 |
| `DOREPONCE(self, name)` | 标记 Lua 声明的属性为脏 |
| `DOREPONCE_NATIVE(self, name)` | 标记 C++/蓝图声明的属性为脏 |
| `ForceNetUpdate()` | 强制立即触发一次网络更新 |

<br>

---

## 相关文档

- [网络同步系统介绍](#/wiki?h=HCf5tKhn) —— 属性同步基础概念、监听 `OnRep_变量名()` 写法、RPC 同步方法
- [绿洲启元玩法开发框架介绍](#/wiki?h=PjwNIgp0) —— DS / Client 协作模型、`GameMode` / `GameState` / `PlayerController` / `PlayerState` 适用场景
- [修改主角属性](#/wiki?h=pEl94JLX) —— 玩家属性在 `PlayerState` / `PlayerPawn` 上的存放与修改实践

<br>
