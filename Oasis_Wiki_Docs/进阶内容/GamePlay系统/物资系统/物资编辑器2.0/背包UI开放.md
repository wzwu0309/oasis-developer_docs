---
title: "背包UI开放"
path_hash: "Wfut09Mv"
category: "wiki"
breadcrumb: "进阶内容 / GamePlay系统 / 物资系统 / 物资编辑器2.0 / 背包UI开放"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=Wfut09Mv"
---

# 背包UI开放

背包UI的开放允许开发者自定义V2背包的每一个UI控件，做出不同风格的背包面板，在控件模板的lua中自定义显示逻辑。

<br>

## 配置方式

在【UI编辑器】->【元件】中找到背包各部位对应的控件UI模板，选择需要创建的自定义背包UI控件。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/PZ3TAimage.png)

在【玩法通用设置】->【GamePart】中添加【GP_Backpack_V2】，创建一个自定义的V2背包UI组件 ``BP_BackpackUIComponentV2_Custom``。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/DiHDCimage.png)

在V2背包UI组件中替换背包对应部位的UI控件。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/skNbUimage.png)

<br>

## 各部位控件的lua和效果展示

### 背包入口按钮

**Lua**

核心的Lua实现是背包的容量更新：

```lua
---更新容量显示
function Bag_1_Enter:UpdateCapacity(CurrentCount, MaxCapacity)
    self.CurrentCapacity = CurrentCount or 0
    self.MaxCapacity = MaxCapacity or 1
    
    -- 计算进度百分比
    local Percent = 0
    if self.MaxCapacity > 0 then
        Percent = math.min(self.CurrentCapacity / self.MaxCapacity, 1.0)
    end

    -- 满容状态
    local bFull = self.CurrentCapacity >= self.MaxCapacity
    if bFull then
        self.Image_FullStatus:SetVisibility(ESlateVisibility.Visible)
    else
        self.Image_FullStatus:SetVisibility(ESlateVisibility.Hidden)
    end

    -- 容量进度条
    local DMI = self.Image_BackPackCDBar:GetDynamicMaterial()
    if DMI then
        DMI:SetScalarParameterValue("Mask_Percent", Percent)
        if bFull then
            self.Image_BackPackCDBar:SetVisibility(ESlateVisibility.Hidden)
        else
            self.Image_BackPackCDBar:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        end
    end
end

```

**效果**

无背包：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/VMysmimage.png)

一级包：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/TVSR0image.png)

二级包：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/JDHvrimage.png)

三级包

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/iBYlDimage.png)

背包满：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/CACKnimage.png)

---

### 背包面板

#### 背包主UI面板

**全屏背包主UI面板**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/GAy2Kimage.png)

**半屏背包主UI面板**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/LgfJOimage.png)

**Lua**

1. 初始化与事件绑定：
- 收集 4 个货币条控件（默认折叠）、隐藏底部栏
- 绑定 ReuseListSp_Backpack.OnUpdateItem（行刷新）和 5 个按钮点击：整理、打开/关闭仓库、存入/取出代币

2. 上下文注入——核心入口：
- 系统侧把一个 Context 表注入进来，含：屏型 BackpackType、数据查询函数（GetGroupDatas/GetTotalGrid/GetSortInfo/GetCoinDatas 等）、事件分发 OnEvent
- 据此设置 self.RowNum = ROW_NUM_BY_TYPE[BackpackType] or 3（行格数真源，已改 3）

3. 列表行类装配：
- 按屏型从组件配置读行类（Widget_BackpackFullItemGroup/HalfItemGroup），异步加载后 SetItemClass 给 ReuseList，延迟一帧 ReloadList() 重建

4. 列表驱动：
- ReloadList：Reload(ceil(GetTotalGrid()/RowNum)) —— 总行数就在这里决定
- OnUpdateItem(Widget, Idx)：逐行调 Context.GetGroupDatas(Idx, Widget.Cnt) 取该行数据，组装参数后调 Full_Row:UpdateItemData(...) 下发；行内事件经 Emit 转发回 Context

5. 事件转发：
- 整理背包直接调系统 API；其余（OpenWarehouse/ShowCoinPanel/SelectSort 等）全部以字符串事件上报给 Context 处理，面板自身不做业务逻辑

6. 辅助 UI 状态：
- 货币条渲染 SetCoinValues（最多 4 个）、仓库入口显隐 RefreshWarehouseEntry（支持 Switcher/独立按钮两种结构）、存取代币按钮态 RefreshTokenButtons、标题计数 SetTitleCount、容量变化回调 OnMaxCapacityChanged（重算行数 Reload）、防抖刷新、析构解绑

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/csKlMimage.png)

<br>

#### 背包格子UI模板

背包格子控件用于承接背包相关的数据，如显示物品“新”、物品格子锁定、解锁货币等信息。

**Lua**

核心的Lua实现是背包格子的新、解锁：

```lua
---更新格子解锁状态
---@param State EBackpackItemState @格子状态, 默认为Unlock
function Bag_3_Grid:UpdateItemState(State)
    self.State = State
    if State == nil then
        State = EBackpackItemState.Unlock
    end

    if State == EBackpackItemState.Lock then -- 格子上锁
        if self.UGC_Common_Item_UIBP then
            self.UGC_Common_Item_UIBP:SetVisibility(ESlateVisibility.Collapsed)
        end
        self.CanvasPanel_Lock:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
    else
        -- 解锁格子
        if self.UGC_Common_Item_UIBP then
            self.UGC_Common_Item_UIBP:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        end
        self.CanvasPanel_Lock:SetVisibility(ESlateVisibility.Collapsed)
    end
end


---显示 新 标记
---@param bNew boolean @是否显示 新 标记
function Bag_3_Grid:SetIsNewItem(bNew)
    if bNew and self.ItemDefineID and self.ItemDefineID.TypeSpecificID > 0 then
        self.CanvasPanel_New:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
    else
        self.CanvasPanel_New:SetVisibility(ESlateVisibility.Collapsed)
    end
end
```

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/FK7whimage.png)

<br>

#### 物品显示UI模板

通用物品格子控件用于显示物品图标、品质背景、品质条、数量文本、耐久遮罩和配件品质点列表，以及物品拖拽起来显示的图标。

配置位置在【玩法通用设置】->【物品】：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/JWJpcimage.png)

其中，物品格子的品质底图（Image_QualityBarBg）、品质条（Image_QualityBar），会读取物品物品的品质配置：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/xz2meimage.png)

**Lua**

核心的Lua实现是物品的信息显示：

```lua
---设置物品信息
---根据物品ID或DefineID设置物品的图标、品质、数量等显示信息。
---传入nil时显示空状态（空图标），传入DefineID时会额外显示实例的配件信息和耐久信息。
---Count大于1时显示数量文本。
---@param ItemData {Item: number|ItemDefineID, Count: number} @物品信息表，Item为物品ID或DefineID（nil则显示空状态），Count为物品数量
function Bag_2_Common:SetItemInfo(ItemData)
    self:Clear();

    if ItemData == nil then
        return
    end

    local Item = ItemData.Item
    if Item == nil then
        Item = ItemData.ItemDefineID or ItemData.ItemID

        if Item == nil then
            return
        end
    end

    local Count = ItemData.Count or 0

    if type(Item) == "number" then
        self.ItemID = Item
    else
        self.ItemDefineID = totable(Item)
        self.ItemID = Item.TypeSpecificID
    end

    -- 防御：无效 ItemID 直接保持空状态，避免异步加载空路径
    if not self.ItemID or self.ItemID <= 0 then
        return
    end

    self.Image_Null:SetVisibility(ESlateVisibility.Collapsed)
    self.CanvasPanel_Icon:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
    self.Image_Icon:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
    
    -- 异步加载物品图标（使用带皮肤的接口，优先显示玩家商业化皮肤图标）
    local weakSelf = WeakObjectPtr(self)
    local LocalPC = UGCGameSystem.GetLocalPlayerController()
    
-- 根据传入参数类型选择不同的接口
    local IconPath, Quality
    if self.ItemDefineID then
        IconPath = UGCItemSystemV2.GetItemIconWithPlayerSkinV2ByDefineID(self.ItemDefineID, LocalPC)
        Quality = UGCItemSystemV2.GetItemQualityV2ByDefineID(self.ItemDefineID)
    else
        IconPath = UGCItemSystemV2.GetItemIconWithPlayerSkinV2(self.ItemID, LocalPC)
        Quality = UGCItemSystemV2.GetItemQualityV2(self.ItemID)
    end
    
    UGCObjectUtility.AsyncLoadObjectBySoftPath(IconPath, function(LoadedTexture)
        if weakSelf:IsValid() then
            weakSelf:Get().Image_Icon:SetBrushFromTexture(LoadedTexture, false)
        end
    end)
    self:SetQuality(Quality)

    if Count and Count > 1 then
        self.TextBlock_Num:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
    end
    self.TextBlock_Num:SetText(tostring(Count))

    -- 如果是实例物品
    if self.ItemDefineID then
        -- 耐久遮罩
        self:UpdateDurabilityMask();

        -- 右上角 配件信息
        self:UpdateAttachInfo();
    end
end
```

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/ImCz3image.png)

<br>

#### 背包格子行UI模板

**全屏背包格子行UI模板**

全屏背包格子行UI模板，默认为四个物品一行：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/DfmYSimage.png)

**半屏背包格子行UI模板**

半屏背包格子行UI模板，默认为两个物品一行：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/L85kOimage.png)

注意，如果需要修改背包行的个数，除了在ItemSlot 上修改覆盖宽高之外，还需要创建一个背包格子UI，将其尺寸设置为需要的尺寸：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/Nyfinimage.png)

---

### 武器装备面板

#### 主武器UI模板

装备品质背景 ``Image_QualityBar`` 会读取【玩法通用配置】上的 ``装备品质条纹理路径``。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/67h8himage.png)

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/ToGK6image.png)

**Lua**

核心的实现是武器数据更新：

```lua
--更新武器展示信息
--@param data table 武器数据
function MainWeapon:UpdateCurrentDisplay(data)
    self:RefreshWeaponDragMode()
    if data == nil then
        return
    end

    if self.TextBlock_TypeName then
        self.TextBlock_TypeName:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        local SlotDisplayName = nil
        if self.SlotName then
            SlotDisplayName = UGCItemSystemV2.GetDisplayNameBySlotName(self.ItemID, self.SlotName)
        end
        self.TextBlock_TypeName:SetText(SlotDisplayName or self.SlotName or "")
    end

    if self.ItemID and self.ItemID > 0 then
        if self.Image_QualityBar then
            self.Image_QualityBar:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        end
        if self.Image_Weaponcucoloris then
            self.Image_Weaponcucoloris:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        end

        local ItemName, Quality
        if self.ItemDefineID then
            ItemName = UGCItemSystemV2.GetItemNameV2ByDefineID(self.ItemDefineID)
            Quality = UGCItemSystemV2.GetItemQualityV2ByDefineID(self.ItemDefineID)
        else
            ItemName = UGCItemSystemV2.GetItemNameV2(self.ItemID)
            Quality = UGCItemSystemV2.GetItemQualityV2(self.ItemID)
        end
        local QualityBgPath = UGCItemSystemV2.GetEquipmentQualityTexturePath(Quality)

        if self.TextBlock_TypeName then
            self.TextBlock_TypeName:SetText(ItemName)
        end

        if self.Image_QualityBar then
            self.Image_QualityBar:SetVisibility(ESlateVisibility.Collapsed)
        end
        if self.Image_QualityBg then
            self.Image_QualityBg:SetVisibility(ESlateVisibility.Collapsed)
        end
        local QualityBgWidget = self.Image_QualityBar or self.Image_QualityBg
        if QualityBgWidget and QualityBgPath then
            QualityBgWidget:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
            local weakSelf = WeakObjectPtr(self)
            UGCObjectUtility.AsyncLoadObject(QualityBgPath, function(LoadedTexture)
                if weakSelf:IsValid() then
                    local selfObj = weakSelf:Get()

                    if selfObj.Image_QualityBar then
                        selfObj.Image_QualityBar:SetBrushFromTexture(LoadedTexture, false)
                    elseif selfObj.Image_QualityBg then
                        selfObj.Image_QualityBg:SetBrushFromTexture(LoadedTexture, false)
                    end
                end
            end)
        end

        if self.Image_TitleQualityBg then
            local TitleQualityBgPath = UGCItemSystemV2.GetQualityBarTexturePath(Quality)
            if TitleQualityBgPath then
                local weakSelf = WeakObjectPtr(self)
                UGCObjectUtility.AsyncLoadObject(TitleQualityBgPath, function(LoadedTexture)
                    if weakSelf:IsValid() then
                        local selfObj = weakSelf:Get()
                        if selfObj and selfObj.Image_TitleQualityBg then
                            selfObj.Image_TitleQualityBg:SetBrushFromTexture(LoadedTexture, false)
                            selfObj.Image_TitleQualityBg.Brush.TintColor = {SpecifiedColor = {R = 1, G = 1, B = 1, A = 0.45}, ColorUseRule = 0}
                        end
                    end
                end)
            end
        end

        if self.Image_Weaponcucoloris then
            local LocalPC = UGCGameSystem.GetLocalPlayerController()
            local weakSelf = WeakObjectPtr(self)
            local BigIconPath
            if self.ItemDefineID then
                BigIconPath = UGCItemSystemV2.GetBigIconTextureWithPlayerSkinV2ByDefineID(self.ItemDefineID, LocalPC)
            else
                BigIconPath = UGCItemSystemV2.GetBigIconTextureWithPlayerSkinV2(self.ItemID, LocalPC)
            end
            if BigIconPath then
                UGCObjectUtility.AsyncLoadObjectBySoftPath(BigIconPath, function(LoadedTexture)
                    if weakSelf:IsValid() then
                        local selfObj = weakSelf:Get()
                        if selfObj and selfObj.Image_Weaponcucoloris then
                            selfObj.Image_Weaponcucoloris:SetBrushFromTexture(LoadedTexture, false)
                        end
                    end
                end)
            end
        end

        local PP = UGCGameSystem.GetLocalPlayerPawn()
        if PP then
            local UsingWeapon = UGCWeaponManagerSystem.GetCurrentWeapon(PP)
            if UsingWeapon then
                if self.ItemDefineID then
                    local bIsCurrentWeapon = (UsingWeapon.ItemDefineID.InstanceID == self.ItemDefineID.InstanceID)
                    if self.CurrentUsingText then
                        if bIsCurrentWeapon then
                            self.CurrentUsingText:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
                        else
                            self.CurrentUsingText:SetVisibility(ESlateVisibility.Collapsed)
                        end
                    end
                elseif self.CurrentUsingText then
                    self.CurrentUsingText:SetVisibility(ESlateVisibility.Collapsed)
                end
            end
        end

        if PP and not IsMeleeSlot(self.SlotName) then
            self:RetryGetWeapon(10, 0.02, function(Weapon)
                if Weapon then
                    if self.LastWeapon == nil or self.LastWeapon ~= Weapon then
                        if CheckObjectContainsField(Weapon, "OnCurBulletChange") then
                            Weapon.OnCurBulletChange:Add(function()
                                self:UpdateWeaponBulletCount(Weapon)
                            end)
                        end
                    end
                    self.LastWeapon = Weapon

                    self:UpdateWeaponBulletCount(Weapon)
                    self:UpdateBulletType(Weapon)
                end
            end)
        end

        self:RefreshWeaponDragMode()
        self:EnsureFittingWidgets(function()
            self:UpdateAttachUI()
        end)
    end
end
```

**效果**

> 如果想要在装备栏上挂接自定义的UI组件，需要在UI更新的时候监听 data 是否为空，若为空则需要手动隐藏

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/S0U4Pimage.png)

---

#### 副武器UI模板

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/C1H58image.png)

---

#### 近战武器UI模板

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/qZ8TXimage.png)


#### 配件槽位UI模板

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/HqIjIimage.png)

<br>

### 穿戴装备面板

#### 身上装备UI模板

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/aUS1zimage.png)

#### 身上装备槽UI模板

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/zO3lBimage.png)

<br>

### 物品详情面板

#### 物品详情UI模板

**Lua**

核心实现是异步加载装备Widget、武器属性框Widget、配件列表Widget。

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/DxXGKimage.png)

---

#### 武器属性框UI模板

武器属性框UI是一个容器，用来显示下面的武器属性条UI。

**Lua**

核心的实现是计算武器的各个维度的属性值：

```lua
local function CalculateWeaponPropertyList(ItemData)
    if not ItemData then return {} end

    local ItemID = (ItemData.ItemDefineID and ItemData.ItemDefineID.TypeSpecificID or 0)
    if ItemID <= 0 then ItemID = ItemData.ItemID or 0 end

    local ItemHandle = UGCItemSystemV2.GetConfigItemHandle(ItemID)
    if not ItemHandle then
        return {}
    end

    local PC = UGCGameSystem.GetLocalPlayerController()
    local WeaponClass = ItemHandle:GetWeaponClass()
    local Weapon = UGCGameSystem.NewObject(PC, WeaponClass)
    if not Weapon or not UE.IsValid(Weapon) then
        return {}
    end

    local isOverride = ItemHandle.bIsAttributeOverride

    -- 最大值（用于计算百分比）
    local MaxPower        = 150
    local MaxShootRange   = 2000   -- 单位m，原始值单位cm
    local MaxStability    = 10
    local MaxClipCapacity = 120
    local MaxShootSpeed   = 600

    -- 威力
    local power = isOverride and ItemHandle.BaseImpactDamage or Weapon:GetBulletBaseDamage()

    -- 射程（原始单位cm，显示单位m）
    local shootRange = isOverride and ItemHandle.BulletRange or Weapon:GetBulletRangeEntity()

    -- 稳定性
    local vRecoil      = Weapon:GetVerticalRecoilFactorModifier()
    local hRecoil      = Weapon:GetHorizontalRecoilFactorModifier()
    local shake        = Weapon:GetAnimationKickFromEntity()
    local recoilFactor = isOverride and ItemHandle.RecoilFactor or Weapon.RecoilFactorWrapper.InnerDataProp
    local stability    = (vRecoil + hRecoil) * recoilFactor + shake

    -- 弹夹容量（先通过接口获取，再根据覆盖模式取值）
    local clipCapacity = Weapon:GetMaxBulletNumInOneClipFromEntity(true)
    if isOverride then
        clipCapacity = ItemHandle.MaxBulletNumInOneClip
    else
        clipCapacity = Weapon.MaxBulletNumInOneClipWrapper.InnerDataProp
    end

    -- 射速
    local shootInterval  = Weapon:GetShootIntervalFromEntity()
    local reloadSpeed    = Weapon:GetReloadTime()
    local intervalFactor = isOverride and ItemHandle.ShootIntervalFactor or Weapon.ShootIntervalFactorWrapper.InnerDataProp
    if intervalFactor == nil or type(intervalFactor) ~= "number" then
        intervalFactor = 1
    end
    -- reloadSpeed 可能返回 -1（表示不支持换弹），此时不应计入射速计算
    local reloadContribution = (clipCapacity > 0 and reloadSpeed and reloadSpeed > 0) and (reloadSpeed / clipCapacity) or 0
    local divisor            = shootInterval + reloadContribution
    local shootSpeed         = divisor > 0 and (60 / divisor * intervalFactor) or 0

    return {
        { name = "威力",   value = power        / MaxPower,             rawValue = math.floor(power) },
        { name = "射程",   value = shootRange    / MaxShootRange / 100,  rawValue = math.floor(shootRange / 100) },
        { name = "稳定性", value = stability     / MaxStability,         rawValue = math.floor(stability) },
        { name = "容量",   value = clipCapacity  / MaxClipCapacity,      rawValue = math.floor(clipCapacity) },
        { name = "射速",   value = shootSpeed    / MaxShootSpeed,        rawValue = math.floor(shootSpeed) },
    }
end
```

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/cKYP8image.png)

---

#### 配件列表UI模板

**Lua**

核心实现是初始化配件信息：

```lua
---初始化配件展示信息（图标、名称、品质、描述）
---@param InParams table|nil @参数表 {DefineID: FItemDefineID, ItemID: number}
function Bag_8_ListAtt:InitData(InParams)
    InParams = InParams or {}
    self.AttachItem = InParams
    self:Clear()

    local DefineID = InParams.DefineID
    local ItemID = 0
    if (DefineID and DefineID.TypeSpecificID or 0) > 0 then
        ItemID = DefineID.TypeSpecificID
    elseif InParams.ItemID and InParams.ItemID > 0 then
        ItemID = InParams.ItemID
    end
    if ItemID <= 0 then
        self:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        return
    end

    local LocalPC = UGCGameSystem.GetLocalPlayerController()
    local IconSoftPath, Quality, ItemName, desc
    if DefineID then
        IconSoftPath = UGCItemSystemV2.GetItemIconWithPlayerSkinV2ByDefineID(DefineID, LocalPC)
        Quality = UGCItemSystemV2.GetItemQualityV2ByDefineID(DefineID)
        ItemName = UGCItemSystemV2.GetItemNameV2ByDefineID(DefineID)
        desc = UGCItemSystemV2.GetItemDetailV2ByDefineID(DefineID)
    else
        IconSoftPath = UGCItemSystemV2.GetItemIconWithPlayerSkinV2(ItemID, LocalPC)
        Quality = UGCItemSystemV2.GetItemQualityV2(ItemID)
        ItemName = UGCItemSystemV2.GetItemNameV2(ItemID)
        desc = UGCItemSystemV2.GetItemDetailV2(ItemID)
    end

    -- 设置物品图标
    local IconPath = KismetSystemLibrary.BreakSoftObjectPath(IconSoftPath)
    if IconPath then
        if self.Image_Icon then
            self.Image_Icon:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
            FuncUtil.SetImageWithPathAsync(self.Image_Icon, IconPath)
        end
    end

    -- 品质背景
    local QualityBgPath = UGCItemSystemV2.GetQualityTexturePath(Quality)
    if QualityBgPath and self.Image_Bg then
        self.Image_Bg:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        FuncUtil.SetImageWithPathAsync(self.Image_Bg, QualityBgPath)
    end

    -- 物品名称
    if self.TextBlock_IconName then
        self.TextBlock_IconName:SetText(ItemName)
    end

    -- 物品描述
    if self.UTRichTextBlock_describe then
        self.UTRichTextBlock_describe:SetText(desc)
    end
end
```

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/iq6U2image.png)

---

#### 武器属性条UI模板

武器属性条UI模板用于显示武器的单个属性数值，用进度条显示。

**Lua**

核心的实现是刷新两个物品的Data的对比：

```lua
---刷新数值对比显示
function Bag_7_AttItem:RefreshCompare()
    if self.PrevAttributeNum == nil then
        self.WidgetSwitcher_Num:SetVisibility(ESlateVisibility.Collapsed)
        return
    end

    local curNum = tonumber(self.AttributeNum) or 0
    local prevNum = tonumber(self.PrevAttributeNum) or 0
    local diff = curNum - prevNum

    if diff < 0 then
        self.HorizontalBox_decline:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        self.HorizontalBox_UP:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        self.WidgetSwitcher_Num:SetActiveWidgetIndex(0)
        self.WidgetSwitcher_Num:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        self.TextBlock_decline:SetText(tostring(diff))
    elseif diff > 0 then
        self.HorizontalBox_decline:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        self.HorizontalBox_UP:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        self.WidgetSwitcher_Num:SetActiveWidgetIndex(1)
        self.WidgetSwitcher_Num:SetVisibility(ESlateVisibility.SelfHitTestInvisible)
        self.TextBlock_Up:SetText("+" .. tostring(diff))
    else
        self.WidgetSwitcher_Num:SetVisibility(ESlateVisibility.Collapsed)
    end
end
```

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/IXBkRimage.png)

<br>

### 弹框面板

#### TipsUI模板

配置UI控件之后，参考 [背包接入UGCTips系统](https://developer.gp.qq.com/wikieditor/#/catalog/20463) 进行配置。

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/L37Umimage.png)

---

#### 购买/扩容确认弹框UI模板

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/6IIQLimage.png)

---

#### 取出代币弹框UI模板

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/uCKLmimage.png)

---

#### 丢弃物品弹框UI模板

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/0UV0ximage.png)

---

#### 销毁物品弹框UI模板

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/coCfrimage.png)

---

#### 数量选择控件UI模板

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/N4Y5cimage.png)

<br>

### 仓库面板

**效果**

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/632T3image.png)

需要注意的是，如果要把仓库面板也改成3行，需要把仓库格子UI、仓库格子行UI都配置成同背包面板一致：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/8uhcximage.png)

**Lua**

1. 初始化（Construct/LuaInit）：收集 4 个货币条（默认折叠）、绑定列表刷新与页签/整理按钮事件
2. 行类装配（SetItemClassByConfig）：从注入上下文取行组类路径 → 异步加载 → SetItemClass + 延迟一帧重建（防同帧 Reload 失效）
3. 数据注入（UpdateItemData）：接收 Tabs/GridDatas/Total/Capacity 等，自己算行数 Reload(ceil(Total/GroupSize))，注意 GroupSize = self.RowSize or 4 有个 4 的兜底（首帧 RowSize 未知时按 4 切片）
4. 行数据切片（UGC_ReuseList2_Backpack_OnUpdateItem）：核心渲染——RowSize = Widget.Cnt（从行组控件取实际格数），然后 idx = Idx × GroupSize + i - 1 从全量 GridDatas 切出该行数据下发 Widget:UpdateItemData；同时定位选中物品所在行显示展开按钮，行内事件转回回调表
5. 页签渲染（UGC_ReuseList2_tabBut_OnUpdateItem）：填页签名、按 SelectedTabID 标选中态
6. 辅助（SetCapacity/SetCoinValues/RefreshAllButtonState）：容量计数 Use/Capacity、货币条（≤4）、选中物品变化时刷行按钮态；析构解绑

<br>

## 快捷栏UI UGC化

快捷栏是玩家在局内快速使用消耗品 / 投掷物 / 近战武器的核心交互入口。原生快捷栏由客户端 ``consume_ui`` 与背包 V2 系统深度耦合实现。UGC化目标是把这套能力下沉为可复用的 OpenAPI 控件，让 UGC 蓝图直接挂载、传 Tag 即可使用，无需关心背包事件绑定、排序、置顶、回收等内部逻辑。

### 使用方式

以自定义一个简单的武器快捷栏为例：

1. 【玩法通用设置】->【物品】中勾选 ``启用UGC快捷栏``

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/vPr2pimage.png)

2. 【UI编辑器】中创建一个自定义的快捷栏UI控件

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/eNjn9image.png)

3. 点击【图表】，选中变量 ``CustomizeTagList`` ，默认值中添加武器物品的Tag

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/KeUf0image.png)

4. ``bIsLeft`` 这个变量决定了快捷栏物品的排列方式，比如 ``bIsLeft``为 ``false`` 时，该快捷栏就应当放在屏幕居右，反之亦然

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/zoma4image.png)

5. 在 PlayerController 蓝图中使用接口挂载该UI，同时需要注意调用控件的初始化接口 ``InitConfig()`` ，如果在蓝图中配置了相关参数，这里可不传参，锚点设置可参考 [和平控件锚点](https://developer.gp.qq.com/wikieditor/#/catalog/20097)

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/LQZQlimage.png)

6. 配置完后启用调试，具体效果如下：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/D6Uraimage.png)

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/QZG6simage.png)
