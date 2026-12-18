---
title: "UGC 商业化接口库"
path_hash: "Pu_H6Ipl"
category: "wiki"
breadcrumb: "商业化及功能模板 / UGC 商业化接口库"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=Pu_H6Ipl"
---

# UGC商业化接口库

## 概述

`UGCCommoditySystem` 是 UGC 玩法的商业化库，提供商品购买、物品使用、货币查询等商业化相关 API。系统支持客户端和服务器端调用。

<br>

## 核心概念

### 商品系统

- **商品 (Product)**: 可购买的商品实体，关联到商品表 [`UGCShop`](#/wiki?h=cLfg8n_k&anchor=shang-pin-biao-ugcshop)，包含商品ID、名称、价格、折扣等信息
- **物品 (Commodity)**: 玩家已购买的物品，存储在 `UGCCommodityComponent` 的 `UGCCommodityPlayerData` 中
- **货币 (Ticket)**: 绿洲币，用于购买商品的通用货币
- **启元币 (ActiveCoin)**: 特殊货币，用于特定场景

---

### 商品类型

| 类型                  | 枚举值 | 说明       |
| --------------------- | :----: | ---------- |
| EProductType.Currency |   1   | 货币类商品 |
| EProductType.Item     |   2   | 物品类商品 |

---

### 货币类型

| 类型                       | 枚举值 | 说明     |
| -------------------------- | :----: | -------- |
| [ECurrencyType](#/api?h=xJ2jZ9LX&anchor=ecurrencytype).OasisCoin    |   1   | 绿洲币   |
| [ECurrencyType](#/api?h=xJ2jZ9LX&anchor=ecurrencytype).ActivityCoin |   2   | 启元币   |
| [ECurrencyType](#/api?h=xJ2jZ9LX&anchor=ecurrencytype).OtherCoin    |   3   | 其他货币 |

---

### 售卖状态

| 状态                              | 枚举值 | 说明     |
| --------------------------------- | :----: | -------- |
| [EAvailableForSale](#/api?h=xJ2jZ9LX&anchor=eavailableforsale).NotForSale      |   1   | 不售卖   |
| [EAvailableForSale](#/api?h=xJ2jZ9LX&anchor=eavailableforsale).PermanentSale   |   2   | 永久售卖 |
| [EAvailableForSale](#/api?h=xJ2jZ9LX&anchor=eavailableforsale).LimitedTimeSale |   3   | 限时售卖 |

---

### 限购类型

| 类型                      | 枚举值 | 说明     |
| ------------------------- | :----: | -------- |
| [ELimitType](#/api?h=xJ2jZ9LX&anchor=elimittype).NotLimited     |   1   | 不限购   |
| [ELimitType](#/api?h=xJ2jZ9LX&anchor=elimittype).DailyLimit     |   2   | 每日限购 |
| [ELimitType](#/api?h=xJ2jZ9LX&anchor=elimittype).WeeklyLimit    |   3   | 每周限购 |
| [ELimitType](#/api?h=xJ2jZ9LX&anchor=elimittype).PermanentLimit |   4   | 永久限购 |

---

### 商城类型

| 类型            | 枚举值 | 说明           |
| --------------- | :----: | -------------- |
| [EStoreId](#/api?h=xJ2jZ9LX&anchor=estoreid).InGame |   1   | 战斗内商城     |
| [EStoreId](#/api?h=xJ2jZ9LX&anchor=estoreid).Lobby  |   2   | 玩法详情页商城 |

<br>

## API接口

### 货币查询接口

#### 获取绿洲币

```lua
---生效范围：服务器&客户端
---@param PlayerKey number @玩家PlayerKey，服务器调用必传
---@return number @玩家货币数量
function UGCCommoditySystem.GetTicket(PlayerKey)
```

**说明**：

- 客户端调用时自动获取本地玩家控制器
- 服务器调用时必须传入`PlayerKey`
- 返回当前玩家的绿洲币数量

**使用示例**：

```lua
-- 客户端调用
local ticket = UGCCommoditySystem.GetTicket()

-- 服务器调用
local ticket = UGCCommoditySystem.GetTicket(playerController.PlayerKey)
```

---

### 商品购买接口

#### 购买商品（协议方式）

```lua
---生效范围：客户端
---@param BuyCommodityCMD string @购买协议
---@param Name string @物品名称
---@param Icon string @物品图标
---@param Desc string @物品描述
---@param Count number @单次购买数量
---@param Cost number @单个物品价格，必须传入 GetSellingPriceAfterDiscount 的返回值
---@return PromiseFuture @二次确认弹窗界面对象实例的 PromiseFuture 对象
function UGCCommoditySystem.BuyUGCCommodity(BuyCommodityCMD, Name, Icon, Desc, Count, Cost)
```

**说明**：

- 显示二次确认弹窗
- 自动检查玩家绿洲币余额
- 余额不足时根据配置显示充值提示或返回错误
- 触发购买结果广播 `BuyUGCCommodityResultDelegate`

**注意事项**：

- `Cost` 参数必须使用 `GetSellingPriceAfterDiscount()` 返回的实际价格
- 购买协议需先通过 `RegBuyCMD()` 注册
- 返回的 `PromiseFuture` 对象可用于自定义二次确认界面

---

#### 购买商品（ProductID方式）

```lua
---生效范围：客户端
---@param ProductID number @商品ID
---@param Icon string @物品图标
---@param Desc string @物品描述
---@param Count number @单次购买数量
---@return PromiseFuture @二次确认弹窗界面对象实例的 PromiseFuture 对象
function UGCCommoditySystem.BuyUGCCommodity2(ProductID, Icon, Desc, Count)
```

**说明**：

- 通过商品ID购买，自动从 `UGCShop` 表查询商品信息
- 自动获取商品名称和折后价格
- 其他流程同 `BuyUGCCommodity()`

---

#### 批量购买商品

```lua
---批量购买绿洲商品
---生效范围：客户端
---@param BuyList table @购买列表 {{ProductID=number, Count=number, bCheckPrivilege=boolean}, ...}
---@return PromiseFuture @二次确认弹窗界面对象实例的 PromiseFuture 对象
function UGCCommoditySystem.BuyUGCCommodityBatch(BuyList) end
```

**说明**：

- 批量通过商品ID购买，自动从 `UGCShop` 表查询商品信息
- 自动获取商品名称和折后价格
- 其他流程同 `BuyUGCCommodity2()`
- 任何一个商品购买失败，整个的购买都会失败

---

#### 购买权限商品

```lua
---生效范围：客户端
---@param BuyCommodityCMD string @购买协议
---@param Name string @物品名称
---@param Icon string @物品图标
---@param Desc string @物品描述
---@param Count number @单次购买数量
---@param Cost number @单个物品价格
---@return PromiseFuture
function UGCCommoditySystem.BuyUGCPrivilegeCommodity(BuyCommodityCMD, Name, Icon, Desc, Count, Cost)
```

**说明**：

- 购买时进行玩家特权检查
- 用于需要特权验证的特殊商品

---

### 物品使用接口

#### 使用物品（协议方式）

```lua
---生效范围：客户端
---@param UseCommodityCMD string @使用协议
---@param CommodityID number @物品ID
---@param Name string @物品名称
---@param Icon string @物品图标
---@param Desc string @物品描述
---@param Count number @单次消耗数量
---@param bShowDialog boolean @是否显示二次确认
---@return PromiseFuture @bShowDialog 为 true 时返回二次确认弹窗的 PromiseFuture
function UGCCommoditySystem.UseUGCCommodity(UseCommodityCMD, CommodityID, Name, Icon, Desc, Count, bShowDialog)
```

**说明**：

- `bShowDialog = true`：显示二次确认弹窗
- `bShowDialog = false`：直接执行使用，不显示弹窗
- 触发使用结果广播 `UseUGCCommodityResultDelegate`

---

#### 使用物品（ObjectID方式）

```lua
---生效范围：服务器&客户端
---@param PlayerController PlayerController @玩家控制器，服务器端必传
---@param ObjectID number @虚拟物品ID
---@param Icon string @虚拟物品图标，填 nil 则使用 UGCObject.ItemSmallIcon
---@param Desc string @虚拟物品描述，填 nil 则使用 UGCObject.ItemDesc
---@param Count number @单次消耗数量
---@param bShowDialog boolean @是否显示二次确认（服务器端忽略）
---@return PromiseFuture
function UGCCommoditySystem.UseUGCCommodity2(PlayerController, ObjectID, Icon, Desc, Count, bShowDialog)
```

**说明**：

- 支持服务器端调用
- 客户端调用时 `PlayerController` 可传 nil
- 服务器端调用时 `PlayerController` 必传
- 自动从 `UGCObject` 表获取物品信息

---

### 注册接口（服务器）

#### 注册购买协议

```lua
---生效范围：服务器
---@param BuyCommodityCMD string @购买协议
---@param ProductID number @商品ID
---@param Count number @单次购买数量
function UGCCommoditySystem.RegBuyCMD(BuyCommodityCMD, ProductID, Count)
```

**说明**：

- 将购买协议与商品ID绑定
- 必须在玩家购买前调用

---

#### 注册使用协议

```lua
---生效范围：服务器
---@param UseCommodityCMD string @使用协议
---@param CommodityID number @物品ID
---@param Count number @单次消耗数量
function UGCCommoditySystem.RegUseCMD(UseCommodityCMD, CommodityID, Count)
```

**说明**：

- 将使用协议与物品ID绑定
- 必须在玩家使用前调用

---

### 查询接口

#### 获取玩家物品列表

```lua
---生效范围：服务器 & 客户端
---@param PlayerKey number @玩家PlayerKey，服务器调用必传
---@return table @玩家的物品数据列表 { {CommodityID=xxx, Count=xxx}, ... }
function UGCCommoditySystem.GetUGCCommodityList(PlayerKey)
```

**说明**：

- 返回玩家当前拥有的所有物品
- 每个物品包含 `CommodityID` 和 `Count`

---

#### 获取所有玩家物品列表

```lua
---生效范围：服务器
---@return table @所有玩家的物品数据 { UID: [{CommodityID, Count}, ...] }
function UGCCommoditySystem.GetAllPlayerUGCCommodityList()
```

**说明**：

- 返回战斗服务器中所有玩家的物品数据
- 键为玩家 UID，值为物品列表

---

#### 获取玩家商品限购数据

```lua
---生效范围：客户端
---@return table @玩家的商品限购数据列表 { {ProductID=xxx, BuyProductLimitCount=xxx}, ... }
function UGCCommoditySystem.GetUGCProductList()
```

**说明**：

- 返回玩家已购买商品的限购信息
- 包含商品ID和已购买数量

---

#### 获取所有玩家商品限购数据

```lua
---生效范围：服务器
---@return table @所有玩家的商品限购数据
function UGCCommoditySystem.GetAllPlayerUGCProductList()
```

---

#### 获取折扣后价格

```lua
---生效范围：服务器 & 客户端
---@param BuyCommodityCMDOrProductID string|number @购买协议或商品ID
---@return number @折扣后价格，参数无效返回 nil
function UGCCommoditySystem.GetSellingPriceAfterDiscount(BuyCommodityCMDOrProductID)
```

**说明**：

- 支持传入购买协议字符串或商品ID数字
- 自动计算折扣后的实际售价
- 如果不在折扣时间内，返回原价

**使用示例**：

```lua
-- 方式1: 通过协议
local price = UGCCommoditySystem.GetSellingPriceAfterDiscount("BuyWeapon")

-- 方式2: 通过ProductID
local price = UGCCommoditySystem.GetSellingPriceAfterDiscount(900001)
```

---

### 充值接口

#### 显示充值入口

```lua
---生效范围：客户端
---@return PromiseFuture @充值界面对象的 PromiseFuture
function UGCCommoditySystem.ShowRechargeEntryUI()
```

**说明**：

- 显示绿洲币充值入口[UI](#/api?h=C_l4e6Uq&anchor=ui)
- 需要配置 `UGCOasisTokenInGamePurchaseAndRecharge` 参数
- 如果充值功能关闭，返回取消的 `PromiseFuture`

---

### 清空接口

#### 清空已购买物品

```lua
生效范围：客户端
function UGCCommoditySystem.ClearCommodity()
```

**说明**：

- 清空玩家所有已购买物品
- 通常用于测试或特殊场景

---

## 事件广播

### 购买结果广播

```lua
---@param bSuccess boolean @是否成功
---@param PlayerKey number @玩家PlayerKey
---@param CommodityID number @物品ID
---@param Count number @数量
---@param UID number @玩家UID
---@param ProductID number @商品ID
UGCCommoditySystem.BuyUGCCommodityResultDelegate
```

**触发时机**：玩家购买商品后

**使用示例**：

```lua
UGCCommoditySystem.BuyUGCCommodityResultDelegate:Add(function(bSuccess, PlayerKey, CommodityID, Count, UID, ProductID)
    if bSuccess then
        print("购买成功:", CommodityID, Count)
    else
        print("购买失败")
    end
end)
```

---

### 批量购买结果广播

```lua
---批量购买结果广播
---生效范围：服务器&客户端
---@param bSuccess boolean @是否成功
---@param PlayerKey number @玩家PlayerKey
---@param UID number @玩家UID
---@param CommodityList table @购买结果列表 {{CommodityID=, Count=}, ...}
---@param Context string @上下文
UGCCommoditySystem.BuyUGCCommodityBatchResultDelegate
```

**触发时机**：玩家批量购买商品后

**使用示例**：

```lua
UGCCommoditySystem.BuyUGCCommodityBatchResultDelegate:Add(function(bSuccess, PlayerKey, CommodityList)
    if bSuccess then
        print("批量购买成功:")
    else
        print("批量购买失败")
    end
end)
```

---


### 使用结果广播

```lua
---@param bSuccess boolean @是否成功
---@param PlayerKey number @玩家PlayerKey
---@param CommodityID number @物品ID
---@param Count number @数量
---@param UID number @玩家UID
---@param ProductID number @商品ID
UGCCommoditySystem.UseUGCCommodityResultDelegate
```

**触发时机**：玩家使用物品后

---

### 补偿广播

```lua
---@param PlayerKey number @玩家PlayerKey
---@param UID number @玩家UID
---@param CommodityID number @物品ID
---@param Count number @数量
---@param ProductID number @商品ID
UGCCommoditySystem.CompensateUGCCommodityDelegate
```

**触发时机**：补偿玩家商品后

---

### 物品数据变化广播

```lua
---@param PlayerKey number @玩家PlayerKey
---@param UID number @玩家UID
UGCCommoditySystem.UGCCommodityPlayerDataChangedDelegate
```

**触发时机**：

- 玩家购买商品后
- 玩家使用物品后
- 补偿物品后

---

### 商品列表变化广播

```lua
---@param PlayerKey number @玩家PlayerKey
---@param UID number @玩家UID
UGCCommoditySystem.UGCProductsChangedDelegate
```

**触发时机**：商品列表发生变化时

---

### 跨局物品变化广播

```lua
---@param PlayerKey number @玩家PlayerKey
---@param UID number @玩家UID
---@param CommodityID number @物品ID
---@param Count number @数量
UGCCommoditySystem.BuyUGCCommodityResultBetweenGamesDelegate
```

**触发时机**：

- 在 `PlayerController:Server_OnUGCCommodityPlayerDataReady()` 之前
- 如果本次游戏对局的商品数据跟上一局结算时有差异
- 可以在 `PlayerController:ReceiveBeginPlay()` 里监听

---

## 使用指南

### 完整购买流程

```lua
-- 1. 服务器注册购买协议（GameMode初始化时）
UGCCommoditySystem.RegBuyCMD("BuyWeapon", 900001, 1)

-- 2. 客户端获取商品价格
local price = UGCCommoditySystem.GetSellingPriceAfterDiscount(900001)

-- 3. 显示商品信息并购买
UGCCommoditySystem.BuyUGCCommodity2(
    900001,              -- ProductID
    nil,                 -- Icon（自动使用配置）
    nil,                 -- Desc（自动使用配置）
    1                    -- Count
)

-- 4. 监听购买结果
UGCCommoditySystem.BuyUGCCommodityResultDelegate:Add(function(bSuccess, PlayerKey, CommodityID, Count, UID, ProductID)
    print(string.format("购买结果: %s, 物品ID: %s, 数量: %d", bSuccess, CommodityID, Count))
end)
```

---

### 完整使用流程

```lua
-- 1. 服务器注册使用协议（GameMode初始化时）
UGCCommoditySystem.RegUseCMD("UsePotion", 1001, 1)

-- 2. 客户端使用物品（带确认）
UGCCommoditySystem.UseUGCCommodity2(
    nil,    -- PlayerController（客户端可传nil）
    1001,   -- ObjectID
    nil,    -- Icon（自动使用配置）
    nil,    -- Desc（自动使用配置）
    1,      -- Count
    true    -- bShowDialog
)

-- 3. 监听使用结果
UGCCommoditySystem.UseUGCCommodityResultDelegate:Add(function(bSuccess, PlayerKey, CommodityID, Count, UID)
    print(string.format("使用结果: %s, 物品ID: %s, 数量: %d", bSuccess, CommodityID, Count))
end)
```

---

### 查询玩家背包

```lua
-- 查询当前玩家物品列表
local commodityList = UGCCommoditySystem.GetUGCCommodityList()
if commodityList then
    for _, commodity in ipairs(commodityList) do
        print(string.format("物品ID: %s, 数量: %d", commodity.CommodityID, commodity.Count))
    end
end

-- 查询当前玩家商品限购数据
local productList = UGCCommoditySystem.GetUGCProductList()
if productList then
    for _, product in ipairs(productList) do
        print(string.format("商品ID: %s, 已购买: %d", product.ProductID, product.BuyProductLimitCount))
    end
end
```

---

## 关键要点

### 购买相关

- ✅ 必须使用折后价格：购买时传入的 `Cost` 参数必须通过 `GetSellingPriceAfterDiscount()` 获取，不能直接使用 `UGCShop` 表的配置价格
- ✅ 协议注册：使用协议方式购买前，必须先在服务器调用 `RegBuyCMD()` 注册
- ✅ 余额检查：系统会自动检查玩家绿洲币余额，余额不足时显示充值提示
- ✅ 二次确认：购买时会显示二次确认弹窗，展示商品信息和总价
- ⚠️ 充值配置：绿洲币充值功能需要配置 `UGCOasisTokenInGamePurchaseAndRecharge` 参数

---

### 使用相关

- ✅ 协议注册：使用协议方式使用前，必须先在服务器调用 `RegUseCMD()` 注册
- ✅ 数量校验：使用数量必须是正整数，否则会返回错误
- ✅ 二次确认可选：客户端使用可设置 `bShowDialog` 控制是否显示确认弹窗
- ⚠️ 服务器调用：服务器调用 `UseUGCCommodity2()` 时必须传入 `PlayerController`，否则无效

---

### 数据查询

- ✅ `PlayerKey`处理：服务器调用查询接口必须传入 `PlayerKey`，客户端可省略
- ✅ 空值处理：如果玩家控制器无效，返回 0 或 nil
- ✅ 跨局同步：跨局物品变化通过 `BuyUGCCommodityResultBetweenGamesDelegate` 广播

---

### 价格计算

- ✅ 折扣时间判断：系统会自动判断当前服务器时间是否在折扣有效期内
- ✅ 取整处理：折后价格使用 `math.floor()` 取整
- ✅ 原价返回：不在折扣时间内返回 `UGCShop` 表的 `SellingPrice`

---

## 开发者注意事项

### 购买流程注意事项


⚠️ **充值提示触发条件**：

- 玩家在非灰度的预发布或者正式服，并且玩法开启了充值权限时，会显示充值提示
- 如果充值功能关闭，直接返回余额不足错误

⚠️ **灰度用户处理**：

- 灰度用户不显示充值提示，直接返回余额不足错误
- 可通过 `PlayerController.IsGray` 判断是否灰度用户

---

### 使用流程注意事项

⚠️ **服务器调用限制**：

- 服务器调用 `UseUGCCommodity2()` 时会忽略 `bShowDialog` 参数
- 服务器调用必须传入有效的 `PlayerController`

⚠️ **物品数量检查**：

- 系统不会在客户端检查玩家是否拥有足够的物品数量
- 数量校验由服务器端完成

---

### Delegate 绑定时机

✅ **推荐绑定位置**：

- 购买/使用结果：在 [UI](#/api?h=C_l4e6Uq&anchor=ui) 初始化时绑定
- 数据变化：在 `PlayerController:ReceiveBeginPlay()` 中绑定
- 跨局变化：在 `PlayerController:ReceiveBeginPlay()` 中绑定

⚠️ **避免重复绑定**：

- 同一个 `Delegate` 不要多次绑定
- 使用前可以先用 `:Unbind()` 解除之前的绑定

---

### 性能优化建议

✅ **减少查询频率**：

- 商品价格可以缓存，不要每次购买都查询
- 物品列表变化通过 `Delegate` 监听，不要轮询查询

✅ **批量操作**：

- 批量购买建议使用多个 `PromiseFuture` 并行处理

⚠️ **避免频繁调用**：

- `GetUGCCommodityList()` 在短时间内多次调用返回相同结果
- 通过 `UGCCommodityPlayerDataChangedDelegate` 监听变化

---
