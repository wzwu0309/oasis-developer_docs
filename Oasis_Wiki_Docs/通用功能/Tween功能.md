---
title: "Tween功能"
path_hash: "A7R1H7p7"
category: "wiki"
breadcrumb: "通用功能 / Tween功能"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=A7R1H7p7"
---

# Tween 动画使用指南

**功能名称**

Tween 动画系统提供了一套完整的差值平滑动画能力，支持位置、旋转、颜色等多种数值类型的平滑过渡，适用于 [UI](#/api?h=C_l4e6Uq&anchor=ui) 动效、对象移动、场景变换等多种场景。

## 功能概述

Tween 动画系统是一套基于时间差值的动画框架，通过在指定时间内将数值从起始值平滑过渡到目标值，配合多种缓动算法实现丰富的动画效果。

### 适用场景

Tween 动画系统特别适合以下场景：
- **[UI](#/api?h=C_l4e6Uq&anchor=ui) 动效**：按钮缩放、淡入淡出、颜色变化等界面动画
- **对象移动**：Actor 位置移动、旋转动画
- **场景变换**：摄像机平滑移动、场景元素过渡
- **数值动画**：进度条显示、数值计数动画
- **视觉反馈**：击中特效、状态变化反馈

**注意，Tween动画只在客户端生效，相关的接口也只能在客户端调用。**

### 核心优势

相较于传统的动画实现方式，Tween 动画系统具有以下优势：
- **简单易用**：只需指定起始值、目标值、持续时间和缓动类型即可创建动画
- **灵活控制**：支持暂停、恢复、停止、循环、往返等多种控制方式
- **链式调用**：支持多个动画串联执行，实现复杂的动画序列
- **低学习成本**：基于 Lua API 设计，开发者无需深入了解底层实现

## 功能详解

### 前置依赖

无前置依赖条件。Tween 动画系统作为 UGC 编辑器的内置功能提供，开发者可以直接在 Lua 脚本中调用相关 API。

### 整体简介

#### 功能背景

在游戏开发中，经常需要实现各种平滑过渡动画效果，例如 [UI](#/api?h=C_l4e6Uq&anchor=ui) 元素的淡入淡出、按钮的缩放反馈、场景中物体的移动等。传统的实现方式可能需要：
- 手动编写复杂的插值算法
- 在 Tick 中逐帧更新数值
- 维护动画状态和生命周期

Tween 动画系统提供了一种更简洁的解决方案：
- 通过 API 直接创建动画，自动处理插值计算
- 内置多种缓动算法，只需选择类型即可
- 支持动画控制（暂停、恢复、停止、循环）
- 提供回调机制，在动画完成时执行后续逻辑

#### 工作原理

Tween 动画系统的核心原理是将数值从起始值平滑过渡到目标值，通过缓动函数调整动画的节奏和加速度。

**基本流程：**

1. **定义数值范围**：指定起始值和目标值
2. **设置动画参数**：持续时间和缓动类型
3. **创建动画**：通过 API 创建 Tween 动画
4. **自动执行**：系统在每一帧自动计算当前值
5. **应用数值**：通过回调函数将当前值应用到目标对象

### 详细配置

#### 支持的动画类型

Tween 动画系统支持以下数值类型的动画：

| 动画类型 | API 函数 | 说明 | 适用场景 |
|---------|---------|------|---------|
| **Actor 位置** | `UGCTweenSystem.TweenActorLocation` | Actor 物体位置移动 | 角色移动、道具动画 |
| **Actor 旋转** | `UGCTweenSystem.TweenActorRotation` | Actor 物体旋转动画 | 角色转身、道具旋转 |
| **浮点数值** | `UGCTweenSystem.TweenFloatValue` | 浮点数值变化 | 进度条、数值显示 |
| **向量数值** | `UGCTweenSystem.TweenVectorValue` | 3D 向量变化 | [UI](#/api?h=C_l4e6Uq&anchor=ui) 元素移动、位置调整 |
| **旋转器数值** | `UGCTweenSystem.TweenRotatorValue` | 旋转器变化 | 角度控制、方向变化 |
| **颜色数值** | `UGCTweenSystem.TweenColorValue` | 颜色渐变 | [UI](#/api?h=C_l4e6Uq&anchor=ui) 颜色变化、特效颜色 |

#### 缓动类型（Easing Type）

缓动类型决定了动画的加速度和节奏，系统提供了 33 种缓动算法，对应 Tween.js 的缓动类型：

**基础缓动：**

| 缓动类型 | 效果 | 使用场景 |
|---------|------|---------|
| `Linear` | 线性匀速 | 持续性动画、机械运动 |
| `QuadIn` | 二次加速 | 开始缓慢、逐渐加速 |
| `QuadOut` | 二次减速 | 开始快速、逐渐减速 |
| `QuadInOut` | 二次往返 | 平滑加速减速 |
| `CubicIn/Out/InOut` | 三次缓动 | 平滑过渡效果 |
| `QuartIn/Out/InOut` | 四次缓动 | 较强的加速/减速效果 |

**特殊缓动：**

| 缓动类型 | 效果 | 使用场景 |
|---------|------|---------|
| `SineIn/Out/InOut` | 正弦缓动 | 自然平滑的过渡 |
| `ExpoIn/Out/InOut` | 指数缓动 | 快速加速或减速 |
| `CircIn/Out/InOut` | 圆形缓动 | 圆周运动相关 |
| `ElasticIn/Out/InOut` | 弹性缓动 | 弹簧效果、回弹动画 |
| `BackIn/Out/InOut` | 超出回退 | 超出目标后返回 |
| `BounceIn/Out/InOut` | 弹跳缓动 | 弹跳效果、落地动画 |

**完整缓动类型列表：**
```lua
Linear,
QuadIn, QuadOut, QuadInOut,
CubicIn, CubicOut, CubicInOut,
QuartIn, QuartOut, QuartInOut,
QuintIn, QuintOut, QuintInOut,
SineIn, SineOut, SineInOut,
ExpoIn, ExpoOut, ExpoInOut,
CircIn, CircOut, CircInOut,
ElasticIn, ElasticOut, ElasticInOut,
BackIn, BackOut, BackInOut,
BounceIn, BounceOut, BounceInOut
```

#### 动画参数配置

Tween 动画支持以下配置参数，通过 `UGCTweenSystem.MakeConfig()` 创建：

```lua
local Config = UGCTweenSystem.MakeConfig(0, 1, false, 0)
```

**参数说明：**

| 参数 | 类型 | 说明 | 默认值 |
|------|------|------|--------|
| `Delay` | float | 初始延迟时间（秒） | 0 |
| `RepeatCount` | int32 | 重复次数（-1=无限，0=不重复） | 1 |
| `bYoyo` | bool | 是否往返（A→B→A） | false |
| `RepeatDelay` | float | 每次重复前的等待时间（秒） | 0 |

**参数详细说明：**

- **延迟**：动画执行前的等待时间。例如设置 `Delay = 2.0`，则动画会在 2 秒后才开始执行。
- **循环次数**：
  - `RepeatCount = 0`：只播放一次
  - `RepeatCount = 1`：播放完成后再播放一次
  - `RepeatCount = -1`：无限循环
  - `RepeatCount = N`：总共播放 N+1 次（1 次初始 + N 次重复）
- **往返动画**：开启后，动画会先从起始值到目标值，再从目标值回到起始值。例如设置 `bYoyo = true`，则动画路径为 A→B→A。
- **循环延迟**：每次重复前的等待时间。只在重复次数 > 0 时生效。

### 运行时使用方式

#### 获取 Tween 子系统

通过 `UGCTweenSystem.GetTweenSubsystem()` 获取 Tween 子系统实例，可用于动画配置：

```lua
local TweenSubsystem = UGCTweenSystem.GetTweenSubsystem()
```

#### 创建回调函数

Tween 动画通过回调函数来应用当前值到目标对象。回调函数会在动画每一帧执行，接收当前值作为参数。

**创建回调函数：**

```lua
local Callback = function(Object, Value)
    -- Object 是系统自动传入的占位符（第一个参数）
    -- Value 是当前动画的数值（第二个参数）
    -- 在这里将 Value 应用到目标对象
    self.TargetWidget:SetColorAndOpacity(Value)
end
```

#### 创建 Tween 动画

以下是创建各种类型 Tween 动画的示例：

##### 颜色动画示例

```lua
function TweenColor:Construct()
    -- 定义起始颜色和目标颜色
    local StartColor = KismetMathLibrary.MakeColor(0, 1, 0, 1)  -- 绿色
    local EndColor = KismetMathLibrary.MakeColor(1, 0, 0, 1)    -- 红色

    -- 创建回调函数
    local Callback = function(Object, Value)
        -- Object 是系统自动传入的占位符
        self.TweenTarget:SetColorAndOpacity(Value)
    end

    -- 配置动画参数
    local Config = UGCTweenSystem.MakeConfig(0, -1, false, 0)

    -- 创建颜色动画（1秒持续时间，使用 Linear 缓动）
    self.TweenHandler = UGCTweenSystem.TweenColorValue(
        StartColor,
        EndColor,
        1.0,
        self.TweenType,        -- 缓动类型
        Callback,
        Config
    )

    -- 暂停动画
    UGCTweenSystem.PauseTween(self.TweenHandler)
end
```

##### 移动动画示例

```lua
function TweenMove:Construct()
    -- 定义起始位置和目标位置
    local StartLocation = UGCMathUtility.MakeVector(0, 0, 0)
    local EndLocation = UGCMathUtility.MakeVector(700, 0, 0)

    -- 创建回调函数
    local Callback = function(Object, Value)
        -- Object 是系统自动传入的占位符
        local Slot = UGCWidgetManagerSystem.SlotAsCanvasSlot(self.TweenImage)
        Slot:SetPosition(UGCMathUtility.MakeVector2D(Value.X, 0))
    end

    -- 配置动画参数
    local Config = UGCTweenSystem.MakeConfig(0, -1, false, 0)

    -- 创建向量动画（1秒持续时间）
    self.TweenHandler = UGCTweenSystem.TweenVectorValue(
        StartLocation,
        EndLocation,
        1.0,
        self.TweenType,
        Callback,
        Config
    )

    -- 暂停动画
    UGCTweenSystem.PauseTween(self.TweenHandler)
end
```

##### Actor 位置动画示例

```lua
function MoveActor:Construct()
    local Actor = UGCActorComponentUtility.GetActorByActorInstancePath("UGCmap.MyActor")

    -- 定义目标位置
    local TargetLocation = UGCMathUtility.MakeVector(100, 100, 100)

    -- 配置动画参数
    local Config = UGCTweenSystem.MakeConfig(0, 0, false, 0)

    -- 创建 Actor 位置动画
    local TweenHandler = UGCTweenSystem.TweenActorLocation(
        Actor,
        TargetLocation,
        2.0,
        EEasingType.EaseOutQuad,
        Config
    )
end
```

#### 控制动画

Tween 动画提供了多种控制方式：

##### 暂停/恢复动画

```lua
function PauseCheckBox_OnCheckStateChanged(bIsChecked)
    if not self.TweenHandler then
        return
    end

    if bIsChecked then
        -- 暂停动画
        UGCTweenSystem.PauseTween(self.TweenHandler)
    else
        -- 恢复动画
        UGCTweenSystem.ResumeTween(self.TweenHandler)
    end
end
```

##### 修改动画配置（往返、循环）

```lua
function YoyoCheckBox_OnCheckStateChanged(bIsChecked)
    if not self.TweenHandler then
        return
    end

    -- 动态修改动画配置
    UGCTweenSystem.ConfigureTween(
        self.TweenHandler,
        0,               -- Delay
        -1,              -- RepeatCount（-1 表示无限循环）
        bIsChecked,      -- bYoyo
        0                -- RepeatDelay
    )
end
```

##### 停止动画

```lua
function StopAnimation()
    -- 停止动画，对象会回到起始值
    UGCTweenSystem.KillTween(TweenHandler)
end
```

##### 链式动画

将多个动画串联执行，当前一个动画完成时自动开始下一个动画：

```lua
function ChainAnimations()
    -- 创建第一个动画
    local Handler1 = UGCTweenSystem.TweenColorValue(
        StartColor1,
        EndColor1,
        1.0,
        EEasingType.Linear,
        Callback1,
        Config1
    )

    -- 创建第二个动画
    local Handler2 = UGCTweenSystem.TweenColorValue(
        StartColor2,
        EndColor2,
        1.0,
        EEasingType.EaseInQuad,
        Callback2,
        Config2
    )

    -- 链接动画：Handler1 完成后自动执行 Handler2
    UGCTweenSystem.ChainTween(Handler1, Handler2)
end
```

##### 绑定完成回调

在动画完成时执行特定逻辑：

```lua
function BindCompletionCallback()
    -- 绑定到 Tween
    UGCTweenSystem.BindCompletedDelegate(TweenHandler, function()
        print("动画完成！")
        -- 执行后续逻辑
    end)
end
```

##### 验证动画状态

检查动画是否仍然有效：

```lua
function CheckTweenState()
    local IsValid = UGCTweenSystem.IsTweenValid(TweenHandler)
    if IsValid then
        print("动画正在执行")
    else
        print("动画已停止")
    end
end
```

## 功能使用

### 场景一：UI 按钮缩放动画

当用户点击按钮时，按钮先放大再恢复原大小：

```lua
function Button_OnClicked()
    local Button = self.ClickButton

    -- 定义缩放比例
    local StartScale = 1.0
    local EndScale = 1.2

    -- 创建回调函数
    local Callback = function(Object, Value)
        -- Object 是系统自动传入的占位符
        Button:SetRenderScale(UGCMathUtility.MakeVector2D(Value, Value))
    end

    -- 配置动画
    local Config = UGCTweenSystem.MakeConfig(0, 0, true, 0)

    -- 创建浮点动画（0.2秒）
    local TweenHandler = UGCTweenSystem.TweenFloatValue(
        StartScale,
        EndScale,
        0.2,
        EEasingType.EaseOutQuad,
        Callback,
        Config
    )
end
```

### 场景二：UI 元素淡入淡出

[UI](#/api?h=C_l4e6Uq&anchor=ui) 元素从完全透明到完全不透明：

```lua
function FadeInUI()
    local UIWidget = self.FadeWidget

    -- 定义透明度
    local StartOpacity = 0.0
    local EndOpacity = 1.0

    -- 创建回调函数
    local Callback = function(Object, Value)
        -- Object 是系统自动传入的占位符
        UIWidget:SetRenderOpacity(Value)
    end

    -- 配置动画
    local Config = UGCTweenSystem.MakeConfig(0, 0, false, 0)

    -- 创建浮点动画（1.5秒）
    local TweenHandler = UGCTweenSystem.TweenFloatValue(
        StartOpacity,
        EndOpacity,
        1.5,
        EEasingType.EaseInQuad,
        Callback,
        Config
    )
end
```

### 场景三：进度条加载动画

进度条从 0% 到 100% 平滑增长：

```lua
function LoadingProgress()
    local ProgressText = self.ProgressText

    -- 定义进度
    local StartProgress = 0.0
    local EndProgress = 100.0

    -- 创建回调函数
    local Callback = function(Object, Value)
        -- Object 是系统自动传入的占位符
        -- 更新进度文本
        ProgressText:SetText(string.format("加载中: %.1f%%", Value))
    end

    -- 配置动画
    local Config = UGCTweenSystem.MakeConfig(0.5, 0, false, 0)

    -- 创建浮点动画（5秒）
    local TweenHandler = UGCTweenSystem.TweenFloatValue(
        StartProgress,
        EndProgress,
        5.0,
        EEasingType.Linear,
        Callback,
        Config
    )

    -- 绑定完成回调
    UGCTweenSystem.BindCompletedDelegate(TweenHandler, function()
        print("加载完成！")
        ProgressText:SetText("加载完成: 100%")
    end)
end
```

### 场景四：物体移动动画

场景中的物体从当前位置移动到目标位置：

```lua
function MoveObject()
    local Object = UGCActorComponentUtility.GetActorByActorInstancePath("UGCmap.TargetObject")

    -- 定义起始位置和目标位置
    local StartLocation = Object:GetActorLocation()
    local TargetLocation = UGCMathUtility.MakeVector(500, 500, 200)

    -- 配置动画
    local Config = UGCTweenSystem.MakeConfig(0, 0, false, 0)

    -- 创建 Actor 位置动画（2秒）
    local TweenHandler = UGCTweenSystem.TweenActorLocation(
        Object,
        TargetLocation,
        2.0,
        EEasingType.EaseInOutQuad,
        Config
    )

    -- 绑定完成回调
    UGCTweenSystem.BindCompletedDelegate(TweenHandler, function()
        print("物体已到达目标位置")
    end)
end
```

### 场景五：组合动画序列

先淡入 [UI](#/api?h=C_l4e6Uq&anchor=ui)，再移动到指定位置，最后缩放放大：

```lua
function CombinedAnimationSequence()
    local UIWidget = self.AnimatedWidget

    -- 步骤1：淡入
    local FadeCallback = function(Object, Value)
        -- Object 是系统自动传入的占位符
        UIWidget:SetRenderOpacity(Value)
    end

    local FadeConfig = UGCTweenSystem.MakeConfig(0, 0, false, 0)

    local FadeHandler = UGCTweenSystem.TweenFloatValue(
        0.0,
        1.0,
        1.0,
        EEasingType.EaseInQuad,
        FadeCallback,
        FadeConfig
    )

    -- 步骤2：移动
    local MoveCallback = function(Object, Value)
        -- Object 是系统自动传入的占位符
        local Slot = UGCWidgetManagerSystem.SlotAsCanvasSlot(UIWidget)
        Slot:SetPosition(UGCMathUtility.MakeVector2D(Value.X, Value.Y))
    end

    local MoveConfig = UGCTweenSystem.MakeConfig(0, 0, false, 0)

    local MoveHandler = UGCTweenSystem.TweenVectorValue(
        UGCMathUtility.MakeVector(0, 0, 0),
        UGCMathUtility.MakeVector(200, 100, 0),
        1.0,
        EEasingType.EaseOutQuad,
        MoveCallback,
        MoveConfig
    )

    -- 步骤3：缩放
    local ScaleCallback = function(Object, Value)
        -- Object 是系统自动传入的占位符
        UIWidget:SetRenderScale(UGCMathUtility.MakeVector2D(Value, Value))
    end

    local ScaleConfig = UGCTweenSystem.MakeConfig(0, 0, false, 0)

    local ScaleHandler = UGCTweenSystem.TweenFloatValue(
        1.0,
        1.5,
        0.5,
        EEasingType.EaseOutQuad,
        ScaleCallback,
        ScaleConfig
    )

    -- 链接动画序列
    UGCTweenSystem.ChainTween(FadeHandler, MoveHandler)
    UGCTweenSystem.ChainTween(MoveHandler, ScaleHandler)
end
```

## 使用注意事项

### 基本使用规则

- **正确配置 Config**：通过 `UGCTweenSystem.MakeConfig()` 创建配置
- **回调函数绑定**：使用 `function(Object, Value)` 创建回调函数，其中 Object 是系统自动传入的占位符，Value 是当前的数值，在回调中处理数值应用
- **保存 TweenHandler**：将创建的 `FTweenHandle` 保存到变量中，以便后续控制（暂停、恢复、停止）

### 循环和往返动画

- **往返动画**：设置 `bYoyo = true` 时，动画会从起始值到目标值再回到起始值
- **循环次数**：
  - `RepeatCount = 0`：只播放一次（无往返则 A→B，有往返则 A→B→A）
  - `RepeatCount = 1`：播放完成后再播放一次
  - `RepeatCount = -1`：无限循环
  - `RepeatCount = N`：总共播放 N+1 次
- **循环延迟**：只在重复次数 > 0 时生效，每次重复前的等待时间
- **往返延迟**：往返动画在返回阶段的延迟时间

### 性能优化

- **避免频繁创建动画**：重复使用的动画可以复用 TweenHandler
- **及时停止无用动画**：动画完成后或不再需要时，调用 `KillTween` 停止动画
- **合理设置循环次数**：无限循环的动画会持续消耗资源，谨慎使用
- **批量操作时使用链式动画**：避免同时创建大量动画导致性能下降

### 回调函数使用

- **回调频率**：回调函数会在每一帧执行，避免在回调中执行耗时操作
- **参数说明**：回调函数的第一个参数 `Object` 是系统自动传入的占位符，第二个参数才是当前的数值 `Value`
- **数值应用**：回调中的 `Value` 是当前动画的数值，直接应用到目标对象
- **避免死循环**：不要在回调中创建新的 Tween 动画，否则可能导致无限循环

### 动画冲突

- **同一对象多个动画**：避免对同一属性同时执行多个动画，会产生冲突
- **使用链式动画**：需要对同一对象执行多个动画时，使用 `ChainTween` 串联执行
- **停止动画时注意**：调用 `KillTween` 会停止动画并将对象恢复到起始值

## API 参考

### UGCTweenSystem

**功能说明**：Tween 动画系统的核心 API 库，提供所有动画创建和控制函数。所有接口生效范围为：**服务器&客户端**。

#### MakeConfig

**函数名称：** `UGCTweenSystem.MakeConfig`

**功能说明：** 创建一个 Tween 配置表

**参数说明：**

| 参数 | 类型 | 说明 | 默认值 |
|------|------|------|--------|
| `Delay` | number | 初始延迟（秒） | 0 |
| `RepeatCount` | number | 重复次数（-1 无限，0 不重复） | 1 |
| `bYoyo` | boolean | 是否往返 | false |
| `RepeatDelay` | number | 重复间隔（秒） | 0 |

**返回值：**
- `FUnrealTweenConfig`：Tween 配置对象

**使用示例：**
```lua
local Config = UGCTweenSystem.MakeConfig(0, 1, false, 0)
```

#### GetTweenSubsystem

**函数名称：** `UGCTweenSystem.GetTweenSubsystem`

**功能说明：** 获取 Tween 子系统实例

**返回值：**
- `UTweenSubsystem`：Tween 子系统实例

---

#### TweenActorLocation

**函数名称：** `UGCTweenSystem.TweenActorLocation`

**功能说明：** 移动 Actor 到目标位置

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Actor` | AActor | 目标 Actor |
| `TargetLocation` | FVector | 目标位置 |
| `Duration` | number | 动画时长（秒） |
| `Easing` | EEasingType | 缓动类型（EEasingType 枚举） |
| `Config` | FUnrealTweenConfig | 高级配置（可用 `UGCTweenSystem.MakeConfig()` 创建，不传则使用默认值） |

**返回值：**
- `FTweenHandle`：动画句柄，用于后续控制

#### TweenActorRotation

**函数名称：** `UGCTweenSystem.TweenActorRotation`

**功能说明：** 旋转 Actor 到目标朝向

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Actor` | AActor | 目标 Actor |
| `TargetRotation` | FRotator | 目标旋转 |
| `Duration` | number | 动画时长（秒） |
| `Easing` | EEasingType | 缓动类型（EEasingType 枚举） |
| `bShortestPath` | boolean | 是否走最短路径旋转 |
| `Config` | FUnrealTweenConfig | 高级配置（可用 `UGCTweenSystem.MakeConfig()` 创建，不传则使用默认值） |

**返回值：**
- `FTweenHandle`：动画句柄，用于后续控制

#### TweenFloatValue

**函数名称：** `UGCTweenSystem.TweenFloatValue`

**功能说明：** 对 float 数值进行插值，每帧通过回调返回当前值

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Start` | number | 起始值 |
| `End` | number | 目标值 |
| `Duration` | number | 动画时长（秒） |
| `Easing` | EEasingType | 缓动类型（EEasingType 枚举） |
| `Callback` | function | 每帧回调，参数为当前 float 值 |
| `Config` | FUnrealTweenConfig | 高级配置（可用 `UGCTweenSystem.MakeConfig()` 创建，不传则使用默认值） |

**返回值：**
- `FTweenHandle`：动画句柄，用于后续控制

#### TweenVectorValue

**函数名称：** `UGCTweenSystem.TweenVectorValue`

**功能说明：** 对 FVector 数值进行插值，每帧通过回调返回当前值

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Start` | FVector | 起始向量 |
| `End` | FVector | 目标向量 |
| `Duration` | number | 动画时长（秒） |
| `Easing` | EEasingType | 缓动类型（EEasingType 枚举） |
| `Callback` | function | 每帧回调，参数为当前 FVector 值 |
| `Config` | FUnrealTweenConfig | 高级配置（可用 `UGCTweenSystem.MakeConfig()` 创建，不传则使用默认值） |

**返回值：**
- `FTweenHandle`：动画句柄，用于后续控制

#### TweenRotatorValue

**函数名称：** `UGCTweenSystem.TweenRotatorValue`

**功能说明：** 对 FRotator 数值进行插值，每帧通过回调返回当前值

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Start` | FRotator | 起始旋转 |
| `End` | FRotator | 目标旋转 |
| `Duration` | number | 动画时长（秒） |
| `Easing` | EEasingType | 缓动类型（EEasingType 枚举） |
| `Callback` | function | 每帧回调，参数为当前 FRotator 值 |
| `Config` | FUnrealTweenConfig | 高级配置（可用 `UGCTweenSystem.MakeConfig()` 创建，不传则使用默认值） |

**返回值：**
- `FTweenHandle`：动画句柄，用于后续控制

#### TweenColorValue

**函数名称：** `UGCTweenSystem.TweenColorValue`

**功能说明：** 对 FLinearColor 数值进行插值，每帧通过回调返回当前值

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Start` | FLinearColor | 起始颜色 |
| `End` | FLinearColor | 目标颜色 |
| `Duration` | number | 动画时长（秒） |
| `Easing` | EEasingType | 缓动类型（EEasingType 枚举） |
| `Callback` | function | 每帧回调，参数为当前 FLinearColor 值 |
| `Config` | FUnrealTweenConfig | 高级配置（可用 `UGCTweenSystem.MakeConfig()` 创建，不传则使用默认值） |

**返回值：**
- `FTweenHandle`：动画句柄，用于后续控制

---

#### ConfigureTween

**函数名称：** `UGCTweenSystem.ConfigureTween`

**功能说明：** 配置已创建的 Tween 的高级属性（延迟/循环/Yoyo）

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Handle` | FTweenHandle | 动画句柄 |
| `Delay` | number | 初始延迟（秒） |
| `RepeatCount` | number | 重复次数（-1 为无限循环，0 为不重复） |
| `bYoyo` | boolean | 是否往返播放（A->B->A） |
| `RepeatDelay` | number | 每次重复前的等待时间（秒），默认 0 |

#### ChainTween

**函数名称：** `UGCTweenSystem.ChainTween`

**功能说明：** 链式连接两个 Tween：Parent 完成后自动播放 Child

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Handle` | FTweenHandle | 父动画句柄 |
| `NextHandle` | FTweenHandle | 子动画句柄（将在父动画完成后自动触发） |

**使用示例：**
```lua
UGCTweenSystem.ChainTween(Handler1, Handler2)
```

#### PauseTween

**函数名称：** `UGCTweenSystem.PauseTween`

**功能说明：** 暂停 Tween 动画

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Handle` | FTweenHandle | 动画句柄 |

**使用示例：**
```lua
UGCTweenSystem.PauseTween(TweenHandler)
```

#### ResumeTween

**函数名称：** `UGCTweenSystem.ResumeTween`

**功能说明：** 恢复已暂停的 Tween 动画

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Handle` | FTweenHandle | 动画句柄 |

**使用示例：**
```lua
UGCTweenSystem.ResumeTween(TweenHandler)
```

#### KillTween

**函数名称：** `UGCTweenSystem.KillTween`

**功能说明：** 停止并销毁 Tween 动画

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Handle` | FTweenHandle | 动画句柄 |

**使用示例：**
```lua
UGCTweenSystem.KillTween(TweenHandler)
```

#### IsTweenValid

**函数名称：** `UGCTweenSystem.IsTweenValid`

**功能说明：** 判断 Tween 句柄是否有效（动画是否仍在运行）

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Handle` | FTweenHandle | 动画句柄 |

**返回值：**
- `boolean`：true 表示动画有效，false 表示动画已停止

#### BindCompletedDelegate

**函数名称：** `UGCTweenSystem.BindCompletedDelegate`

**功能说明：** 绑定 Tween 完成回调

**参数说明：**

| 参数 | 类型 | 说明 |
|------|------|------|
| `Handle` | FTweenHandle | 动画句柄 |
| `Callback` | function | 完成时触发的回调函数 |

**使用示例：**
```lua
UGCTweenSystem.BindCompletedDelegate(TweenHandler, function()
    print("动画完成！")
end)
```

### 为什么动画没有执行？

常见原因：
1. **未暂停后恢复**：创建动画后默认会自动执行，如果需要延迟执行，应先调用 `PauseTween` 暂停，然后在需要时调用 `ResumeTween` 恢复
2. **回调函数未正确绑定**：检查回调函数是否为有效的 Lua 函数，并正确接收参数值
3. **对象不存在**：确保目标对象（Widget、Actor）在动画执行时存在

### 如何让动画延迟执行？

设置 `Config.Delay` 参数：

```lua
local Config = UGCTweenSystem.MakeConfig(2.0, 0, false, 0)  -- 延迟 2 秒后执行
```

### 如何实现动画循环？

设置 `Config.RepeatCount` 参数：

```lua
-- 无限循环
local Config = UGCTweenSystem.MakeConfig(0, -1, false, 0)

-- 播放 3 次（1 次初始 + 2 次重复）
local Config = UGCTweenSystem.MakeConfig(0, 2, false, 0)
```

### 如何实现往返动画（A→B→A）？

设置 `Config.bYoyo = true`：

```lua
local Config = UGCTweenSystem.MakeConfig(0, -1, true, 0)  -- 往返循环
```

### 如何选择合适的缓动类型？

根据动画效果选择：
- **Linear**：匀速动画，持续性运动
- **EaseOut**：减速动画，自然停止效果
- **EaseIn**：加速动画，从静止开始
- **EaseInOut**：平滑加速减速，过渡自然
- **Elastic**：弹性动画，回弹效果
- **Bounce**：弹跳动画，落地效果

建议先在 `Template_PlaygroundHub` 工程的 Tween 动画演示页面中查看各种缓动类型的效果。

### 如何停止动画？

根据需求选择：
- **KillTween**：停止动画并恢复到起始值
- **PauseTween**：暂停动画，保持当前值
- **等待动画完成**：使用 `BindCompletedDelegate` 绑定完成回调

### 如何创建复杂动画序列？

使用链式动画 `ChainTween`：

```lua
-- 创建三个动画
local Handler1 = UGCTweenSystem.TweenFloatValue(...)
local Handler2 = UGCTweenSystem.TweenFloatValue(...)
local Handler3 = UGCTweenSystem.TweenFloatValue(...)

-- 链接动画序列
UGCTweenSystem.ChainTween(Handler1, Handler2)
UGCTweenSystem.ChainTween(Handler2, Handler3)
```

### 循环动画会在什么时候触发完成回调？

- **RepeatCount = 0 或 RepeatCount > 0 且 bYoyo = false**：动画完成时触发
- **RepeatCount > 0 且 bYoyo = true**：每次往返完成时触发（包括最后一次）
- **RepeatCount = -1**：不会触发完成回调

### 如何在动画执行过程中修改参数？

使用 `UGCTweenSystem.ConfigureTween`：

```lua
UGCTweenSystem.ConfigureTween(
    TweenHandler,
    0,          -- Delay
    -1,         -- RepeatCount
    true,       -- bYoyo
    0           -- RepeatDelay
)
```

### 同一个对象可以同时执行多个动画吗？

技术上可以，但建议避免：
- **不同属性**：可以同时执行（如位置和旋转）
- **同一属性**：会产生冲突，导致动画效果混乱
- **解决方案**：使用链式动画串联执行，或停止当前动画后再创建新动画
