---
title: "PCG工具箱"
path_hash: "ck_uXdCp"
category: "wiki"
breadcrumb: "新手入门 / 游戏场景 / 场景编辑基础 / PCG工具箱"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=ck_uXdCp"
---

# PCG工具箱

在绿洲启元编辑器中，开发者可以使用PCG工具箱，快速编辑并生成路面。它由样条线组件（Spline）和程序化生成（PCG）相关的规则组成，通过调整曲线和改变配置规则，可以生成不同效果的道路、桥梁和交叉路口。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/IXcxhimage.png)

<br>

## 操作界面

在模式编辑中选择进入PCG工具箱，然后选择需要生成的道路形式，目前支持生成道路、十字路口和桥梁。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/2WwsRimage.png)

<br>

## 道路编辑

在PCG工具箱选择道路后，进入道路编辑模式，道路编辑模式存在两个状态，说明如下：

|状态|说明|
|:-:|-|
|准备状态|默认状态，可选中已有道路进行移动、节点编辑等操作|
|编辑状态（编辑模式）|创造道路，重绘、修改已有的道路|

### 添加道路

根据自身需求，编辑需要生成的道路风格、道路宽度、附属设施（路灯、栏杆、人行道）。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/8Eablimage.png)

在场景中按下Enter进入编辑状态，点击关卡任意位置即可生成道路起点，再次点击将生成新的路径节点、延伸路径。

![PixPin_2026-04-11_15-20-05-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/oVX6YPixPin_2026-04-11_15-20-05-ezgif.com-video-to-gif-converter.gif)

---

### 修改道路

在准备状态选中道路，然后进入编辑状态，鼠标靠近蓝色Gizmo球，在Gizmo球变成紫色后可点击拾取该节点，再次点击可移动该节点至鼠标对应位置，后续点击将生成新的路径节点、延伸路径。

![PixPin_2026-04-11_15-47-46-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/j6LMLPixPin_2026-04-11_15-47-46-ezgif.com-video-to-gif-converter.gif)

在准备状态选中道路节点并移动，可调整路径的整体走向与大致轮廓；移动道路节点的切线，可精确调节该节点路径的弯曲效果。

![PixPin_2026-04-11_16-58-18-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/ogYMpPixPin_2026-04-11_16-58-18-ezgif.com-video-to-gif-converter.gif)

---

### 删除道路

在准备状态选中道路或道路节点，按下键盘Delete按钮即可删除。

![PixPin_2026-04-11_16-49-37-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/1xLzZPixPin_2026-04-11_16-49-37-ezgif.com-video-to-gif-converter.gif)

---

### 道路吸附

道路具有吸附功能，当鼠标靠近另一条道路的端点时，会出现绿色的“Snapping:true”，则表示吸附激活，新增道路的起点或终点将会吸附在另一条道路上。

![PixPin_2026-04-11_17-16-48-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/zxShgPixPin_2026-04-11_17-16-48-ezgif.com-video-to-gif-converter.gif)

---

### 道路生成模式

点击齿轮进入工具设置（Tool Setting），在样条工具设置（Spline Tool Setting）中的属性【Height Mode】可设置道路的生成模式。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/YreHFimage.png)

|生成模式|说明|图例|
|-|-|-|
|贴地（Ground）|生成的道路自动贴近地面，部分地面可能会超出道路，需要进行微调|![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/pRaKjimage.png)|
|固定高度（Absolute）|以固定的高度生成道路|![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/rgT22image.png)|
|相对高度（Relative）|生成的道路与地面保持相同的高度|![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/zYk4mimage.png)|

<br>

## 交叉路口编辑

在PCG工具箱选择交叉路口后，进入交叉路口编辑模式。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/iTWDVimage.png)

### 添加交叉路口

根据自身需求，编辑需要生成交叉路口的风格、宽度、类型以及附属设施（路灯、栏杆、人行道）。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/rWFHHimage.png)

在场景中滚动鼠标滚轮，可以调整交叉口的旋转角度，按下Ctrl+左键生成交叉路口。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/kbOa0image.png)

交叉口和道路起始点，可以相互吸附，吸附发生时，会出现绿色标记。

![PixPin_2026-05-06_20-15-15-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/y7TXnPixPin_2026-05-06_20-15-15-ezgif.com-video-to-gif-converter.gif)

<br>

## 桥梁编辑

在PCG工具箱选择桥梁后，进入桥梁编辑模式。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/OUfcWimage.png)

根据自身需求，编辑需要生成桥梁的风格、宽度以及附属设施（路灯、栏杆、人行道）。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/wMDDzimage.png)

桥梁的编辑方式和道路的类似，主要区别在于桥梁会根据当前的高度，自动生成桥墩。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/N7Go7image.png)

<br>

---

## 植被编辑

### 植被工具功能概述

植被工具通过在场景中绘制 Mask（遮罩）标记生态区域，再为不同颜色的区域应用生态配方，完成植被布置。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/bcigeimage.png)

### 界面说明

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/k8OhKimage.png)

| 名称 | 说明 |
| -- | -- |
| 【基础工具设置】 | 用于切换参数面板和绘制视角。 |
| 【参数面板】 | 查看和选择生态配方时，使用【用户参数面板】。 |
| 【绘制视角】 | 可选择【俯视正交】或【普通视角】。 |
| 【笔刷设置】 | 【笔刷半径】用于调整绘制范围，也可以通过 `Ctrl + 鼠标滚轮` 调整笔刷大小。面板还提供【边缘衰减(%)】设置项。 |
| 【数据层设置】 | 用于选择当前绘制的生态层。不同数据层通过颜色区分，默认绘制第一层 Mask。 |
| 【用户参数面板】 | 用于浏览和选择生态配方。先选中目标数据层，再点击下方配方，将其应用到对应颜色的生态区域。已经应用的配方会高亮显示。 |

---

## 植被编辑操作步骤

在【PCG工具箱】中进入【植被】分类，选择【植被笔刷】，进入植被编辑模式。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/lBDycimage.png)

### 设置绘制视角和笔刷大小

在【基础工具设置】中选择【俯视正交】或【普通视角】。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/yMVEBimage.png)

在【笔刷设置】中调整【笔刷半径】，使笔刷范围适合需要绘制的区域。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/SFhpzimage.png)

### 在场景中绘制 Mask

编辑前检查：只选中一个对应 Actor

- 编辑已有植被：在场景大纲中找到对应的 `BP_UGC_Plant` Actor，并确保已选中且只选中这一个对应 Actor，再进行 Mask 绘制、擦除或配方调整，避免重复生成多个 Actor。
- 首次创建植被：仅在尚无对应 Actor、确实需要新建时，在场景中点击创建；创建后继续编辑时，仍需保持只选中该 Actor。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/R2Sdmimage.png)

确认 Actor 选择正确后，开始使用绘制工具。

按住鼠标左键拖动，绘制需要布置植被的区域。

默认绘制第一层 Mask，示例中对应【树生态1】的绿色区域。

如果当前尚无数据层，可通过面板中的【+】手动添加，也可以直接落笔，由工具自动创建默认数据层。


**绘制快捷操作**

| 操作 | 功能 |
| -- | -- |
| 鼠标左键拖动 | 绘制区域 |
| `Shift + 鼠标左键拖动` | 擦除区域 |
| `Ctrl + 鼠标滚轮` | 调整笔刷大小 |

### 切换生态数据层

在【数据层设置】中选择需要绘制的生态层。

返回场景继续绘制，新绘制的 Mask 使用所选数据层对应的颜色。

为多个区域配置不同生态时，分别选择对应数据层并绘制区域。
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/9fHkGimage.png)
### 应用生态配方

选中目标生态数据层，确认对应的 Mask 颜色。

在下方【用户参数面板】中浏览生态配方。

点击想要使用的配方，将其应用到该数据层对应颜色的区域。

查看配方是否高亮显示，确认当前应用的配方。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/0hpjcimage.png)

### 查看效果并调整

应用配方后，在场景中查看对应 Mask 区域的植被效果。

修改区域范围：先确认选中的数据层，再通过绘制或擦除操作调整 Mask。

更换生态效果：选中对应数据层，再重新选择生态配方。

---

### 操作检查

编辑前：确认已选中且只选中一个对应的 `BP_UGC_Plant` Actor，避免重复生成多个 Actor。

绘制前：确认当前数据层及其颜色，避免画到其他生态层。

应用配方前：确认选中的生态层就是需要配置的区域。

应用配方后：查看配方是否高亮，并检查场景中的植被效果。

笔刷范围不合适时：调整【笔刷半径】，或使用 `Ctrl + 鼠标滚轮` 调整。


---

<br>

## 实例编辑


### 样条实例编辑

在PCG工具箱点击“样条实例”，进入样条实例编辑模式。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/YxwUjimage.png)

根据自身需求，编辑需要生成的样条实例、生成间隔以及大小范围。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/2cLSDimage.png)

样条实例的编辑方式与道路类似。

![splineinstance.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/u5Ogbsplineinstance.gif)

---

### 样条Mesh编辑

样条线 Mesh 允许通过组合多个不同的网格模型，生成多样化的连贯效果

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/UANChimage.png)

在PCG工具箱点击“样条Mesh”，进入样条Mesh编辑模式。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/tUXOPimage.png)

配置属性以及说明如下：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/jpQwvimage.png)

|属性名称|说明|
|:-:|-|
|Select Mesh Mode|选择网格模式，用于控制样条Mesh的生成方式<br>• 随机：根据【Mesh】配置，在生成时随机选择其中一个Mesh<br>• 间隔放置：根据【Mesh】配置，按固定顺序生成|
|Random Seed|随机种子。支持手动输入数值，用于锁定特定的随机效果，避免每次生成的结果过于一致|
|Distance|每个网格的生成长度，单位：cm|
|Mesh|参与生成的网格列表，支持添加多个数组元素|
|Scale Min|生成样条Mesh时的最小缩放倍率|
|Scale Max|生成样条Mesh时的最大缩放倍率|
|Offset Min|生成样条Mesh时的最小位置偏移量|
|Offset Max|生成样条Mesh时的最大位置偏移量|

样条Mesh的编辑方式与道路类似。

![_20260813_164408-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/rNkVs_20260813_164408-ezgif.com-video-to-gif-converter.gif)

<br>

## 自定义效果

如果需要自定义路面效果，可以进入资产编辑器，创建并编辑对应的数据资产，最后在PCG工具箱切换至参数模式（BP Params），选择对应的资产。

![PGC工具箱-数据资产.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/J4QCwPGC%E5%B7%A5%E5%85%B7%E7%AE%B1-%E6%95%B0%E6%8D%AE%E8%B5%84%E4%BA%A7.drawio.png)

### 道路数据资产

道路数据资产需要配置以下参数：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/hFravimage.png)

|属性名称|说明|
|:-:|-|
|Mesh|道路模型（需使用通用物件/Spline材质）|
|Offset|道路生成时的偏移量|
|Width|生成道路的宽度，单位：cm|
|Forward|道路延伸方向对应的轴向|
|Up|道路朝向地面的轴向|

---

### 围栏数据资产

围栏数据资产需要配置以下参数：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/HTYTuimage.png)

|属性名称|说明|
|:-:|-|
|Rail Start|起点围栏配置|
|Rail|延伸围栏的连续配置（支持添加多个数组元素，按顺序依次生成）|
|Rail End|终点围栏配置|
|Mesh|围栏模型（需使用通用物件/Spline材质）|
|Offset|围栏生成时的位置偏移量|
|Rotation|围栏生成时的角度偏移量|
|SampleDistance|单次生成围栏的长度，达到该长度后将切换至下一段围栏配置，单位：cm|
|Forward|围栏延伸方向对应的轴向|

---

### 路灯数据资产

路灯数据资产需要配置以下参数：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/voVkximage.png)

|属性名称|说明|
|:-:|-|
|Light|路灯配置组（支持添加多个数组元素，路灯将会按顺序依次生成）|
|Mesh|路灯模型（需使用通用物件/Spline材质）|
|Offset|路灯生成时的位置偏移量|
|Rotation|路灯生成时的角度偏移量|
|Scale|路灯生成时的大小倍率|

在PCG工具箱中配置路灯时，还需设置以下属性：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/UpIgBimage.png)

|属性名称|说明|
|:-:|-|
|Light Sample Distance|相邻路灯之间的间距，单位：cm|
|Light Offset|路灯相对于道路边缘的偏移值，数值越大，路灯越远离道路边缘，单位：cm|

---

### 桥梁数据资产

桥梁会依据以下结构生成：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/h8YIeimage.png)

桥梁数据资产需要配置以下参数：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/FJNSkimage.png)

**Bridge（桥梁主体）**

|属性名称|说明|
|:-:|-|
|Mesh|桥梁主体使用的静态网格资源|
|SampleDistance|控制桥梁主体的生成密度，每达到设定的长度生成一节桥梁，单位：cm|
|Offset|桥梁主体生成时的位置偏移量|
|Forward|桥梁主体延伸方向对应的轴向|
|Up|桥梁主体朝向上方的轴向|

**Foundation（桥梁首尾）**

|属性名称|说明|
|:-:|-|
|Mesh|桥梁首尾使用的静态网格资源|
|Offset|桥梁首尾生成时的位置偏移量|
|Forward|桥梁首尾的朝向轴向|
|Up|桥梁首尾朝向上方的轴向|
|Reverse|是否反转桥梁首尾的生成方向|

**PillarTop（桥墩顶部）**

|属性名称|说明|
|:-:|-|
|Mesh|桥墩顶部使用的静态网格资源|

**PillarMid（桥墩支柱）**

|属性名称|说明|
|:-:|-|
|Mesh|桥墩支柱使用的静态网格资源|

---

### 人行道数据资产

人行道数据资产需要配置以下参数：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/yoL7fimage.png)

|属性名称|说明|
|:-:|-|
|Mesh|作为人行道的静态网格资源|
|SampleDistance|控制人行道的生成密度，每达到设定的长度生成一节人行道，单位：cm|
|Offset|人行道生成时的位置偏移量|
|Width|人行道的生成宽度，单位：cm|
|Height|人行道的生成高度|
|Forward|人行道延伸方向对应的轴向|
|Up|人行道朝向上方的轴向|

<br>

## 道路模型规范

开发者可以根据自身需求制作路面模型，导入的模型中，Pivot需在最左侧，道路延伸方向为X轴正轴，模型导入步骤可参见 [静态模型导入](#/wiki?h=j8B67tVe&anchor=jing-tai-mo-xing-dao-ru)。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/v2sdwimage.png)

细分需保持合适的程度，细分太多会影响性能，细分太少会影响生成道路的效果

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/ZNIBWimage.png)

<br>

## 道路材质规范

编辑道路材质时，必须基于“地砖材质”创建材质实例进行贴图和参数的设置，否则生成路面的效果可能出现异常，材质创建编辑步骤可参见 [材质的创建和编辑](#/wiki?h=Zc31UGxA&anchor=cai-zhi-de-chuang-jian-he-bian-ji)。

> 材质路径：和平精英/美术资源/材质/默认

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/Y5G0ximage.png)
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/5YNOtimage.png)
