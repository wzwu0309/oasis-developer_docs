---
title: "AI地形"
path_hash: "Z6MtrnpJ"
category: "wiki"
breadcrumb: "新手入门 / 游戏场景 / 场景编辑基础 / AI地形"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=Z6MtrnpJ"
---

# AI地形

AI地形生成插件是绿洲启元编辑器内一款基于人工智能技术的自动化工具，旨在帮助开发者快速、高效地创建游戏地形。通过手绘引导与文本描述相结合的方式，开发者可以直观地控制地形的宏观结构与微观细节，无需繁琐的手工雕刻即可生成符合预期的复杂地貌。

## 操作界面

在编辑器主界面的工具栏，点击【AIGC创作平台】，再选择【AI地形】进入AI地形生成插件。

![QQ20261103-155734.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/Oen98QQ20261103-155734.png)

界面图以及各页面的具体说明如下：

![AI地形2.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/CZK82AI%E5%9C%B0%E5%BD%A22.drawio.png)

|序号|页面名称|功能说明|
|:-:|:-:|-|
|A|功能与参数区|选择Terrain（地形）、Road（道路）或City Layout（城市布局），并调整相关参数|
|B|画布编辑区|绘制地形、编辑道路曲线和城市布局区域|
|C|AI候选图区|显示AI生成的候选效果图|
|D|生成按钮与状态区|开始生成、取消任务并查看当前状态|

<br>

## 配置流程

### 绘制地形

#### 选择地形笔刷

在【功能与参数区】上方的PCG组件库，点击选项“地形”切换至地形绘制模式，选择需要绘制的地形类型，各类地形的特征效果如下：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/fnZ27image.png)

|地形名称|特征说明|
|:-:|-|
|丘陵|中心较高两边较低，坡度较缓|
|山地|中心海拔更高、坡度更明显|
|平原|海拔较低，总体坡度平坦，为画布的默认地形，可作为橡皮擦除其他地形|
|沟壑|中心较低两边较高的地形区域|
|水域|可绘制湖泊、河流等存在水体的区域|

---

#### 画布工具栏

画布上方包含多种画布工具，各功能描述如下：

![AI地形2-第 2 页.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/qLommAI%E5%9C%B0%E5%BD%A22-%E7%AC%AC%202%20%E9%A1%B5.drawio.png)

|序号|功能名称|功能说明|
|:-:|:-:|-|
|A|画布参数|显示当前画布的像素大小以及放大百分比|
|B|清除画布|清空当前绘制内容并恢复基础画布|
|C|平滑预览|勾选后画布内不同地形的边缘显示得更加平滑|
|D|笔刷大小调整|显示笔刷的直径大小，可滑动调整|

---

#### 绘制操作

将鼠标放在画布上时，可看到当前笔刷在画布上影响的大小以及相当于影响地图的大小（如图当前笔刷影响画布直径16像素的圆，相当于实际关卡的128米）。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/jwr6mimage.png)

在画布按住鼠标左键并拖动，可绘制当前选择的地形。

![PixPin_2026-11-04_15-39-26-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/SjdMoPixPin_2026-11-04_15-39-26-ezgif.com-video-to-gif-converter.gif)

在画布滚动鼠标滚轮时将会放大或缩小画布。

![PixPin_2026-11-04_15-45-37-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/a78kyPixPin_2026-11-04_15-45-37-ezgif.com-video-to-gif-converter.gif)

放大画布期间，可按住鼠标右键并拖动，实现移动画布。

![PixPin_2026-11-04_15-56-22-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/u7cCIPixPin_2026-11-04_15-56-22-ezgif.com-video-to-gif-converter.gif)

---

#### 调整地形参数

在【功能与参数区】的详情参数部分可设置生成地形的参数效果，显示模式包括基础模式和专业模式，开发者可根据自身需求以及掌控程度，选择合适的模式进行调配。

> 若不确定参数作用，建议保留默认值。一次只修改少量参数，更容易判断效果变化

##### 基础模式

基础模式提供常用参数，适合大多数用户。第一次使用时建议保持该模式。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/wm9JHimage.png)

常用参数包括以下部分：

- 地形：控制最终地形的水平大小
- 草地：控制草地植被的数量和密度
- 石头：控制石头的数量、大小和分布
- 树木：控制道路两侧是否生成树木，以及树木间距
- 水面：控制生成水面时使用的效果
- 平滑：控制整体地形的平滑程度
- 噪波：控制丘陵、山地和沟壑的生成效果
- 侵蚀：控制地形表面的自然侵蚀效果

---

##### 专业模式

专业模式提供更多精细参数，适合已经完成过基础生成、并希望进一步调整效果的用户。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/shCxIimage.png)

包括以下部分：

- AI 候选图数量
- 更详细的植被参数
- 石头大小与比例
- 树木距离、坡度和缩放
- 地形侵蚀强度
- 网格和高级地形设置

---

### 绘制道路

在【功能与参数区】上方的PCG组件库，点击选项“道路”切换至道路绘制模式。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/1QPzbimage.png)

#### 道路工具栏

画布右上角包含多种道路编辑功能，各功能描述如下：

![AI地形2-第 3 页.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/3hJi4AI%E5%9C%B0%E5%BD%A22-%E7%AC%AC%203%20%E9%A1%B5.drawio.png)

|序号|功能名称|功能说明|
|:-:|:-:|-|
|A|添加道路对象|添加一条新道路|
|B|删除样条线|删除当前选中的道路|
|C|清除所有|清除所有道路|

---

#### 编辑道路曲线

在画布 ```Shift``` + 鼠标左键时，将会添加一条新道路并给新道路添加一个控制点。

![PixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/JX2wGPixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter.gif)

鼠标左键画布空白位置时，将会为当前道路添加控制点，延长道路。

![PixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter (1).gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/QRbmsPixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter%20(1).gif)

鼠标左键拖动控制点，可调整道路的整体走向。

![PixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter (2).gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/LbqJVPixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter%20(2).gif)

鼠标左键拖动控制点的切线端，可调整道路在该控制点附近的弯曲效果。

![PixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter (3).gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/8dcvvPixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter%20(3).gif)

鼠标右键控制点，可删除该控制点。

![PixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter (4).gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/LCLNRPixPin_2026-11-11_16-47-04-ezgif.com-video-to-gif-converter%20(4).gif)

---

#### 道路参数

选择道路后，在【功能与参数区】的详情参数部分可设置生成道路的参数效果，具体说明如下：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/3Rr26image.png)

|参数名称|功能说明|
|:-:|-|
|道路类型|选择生成的道路类型，目前支持选择赛道和桥梁|
|行|划动设置生成道路的车道数量|
|地形适配道路高度|开启后，生成道路/桥梁之后会检测地形是否高于(或穿过)道路平面，并把这些区域的地形高度拉低到道路平面之下，避免地形把道路埋住|
|地形外扩宽度|判断地形是否覆盖/穿插道路时，把道路宽度往外扩的额外宽度(单位:cm，范围:10~5000)。值越大，被拉低的地形带越宽，能更可靠地盖住道路两侧|
|道路贴地|开启后，生成道路时会沿样条重采样并把高度吸附到地形表面，使道路紧贴地表起伏，而不是在控制点之间平滑悬空或插入山体|	
|贴地最大坡度|道路紧贴地面后允许的最大坡度角(单位：度，范围：0~90)。当某段道路贴地后坡度超过该角度时，会按需把这段地形高度往下抹平(只下调、不抬高)，使道路重新贴地后的坡度恰好等于该角度，等于90度时表示不做任何处理|
|离地基准高度|道路作为【抬高地基】随地形起伏时，路面高出正下方地形的基准高度(单位:cm，默认值:30)。样条采样点若低于【地形+该基准】会被抬回，避免路面扎入地形、与地形交叉，与【最大高地高度】共同构成上下限|
|最大离地高度|道路紧贴地面时允许高出地形的最大高度(单位:cm)。开启紧贴地面后采用【限高贴地】:保留道路样条本身的平滑高度，只有当某段道路高出其正下方地形超过该阈值时，才把它下压到【地形高度+该阈值】处，使道路平滑跨越小起伏而不会悬得过高|

---

### 绘制城市区域

#### 工具栏说明

画布右上角包含多种城市编辑功能，各功能描述如下：

![AI地形2-第 4 页.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/GtQOmAI%E5%9C%B0%E5%BD%A22-%E7%AC%AC%204%20%E9%A1%B5.drawio.png)

|序号|功能名称|功能说明|
|:-:|:-:|-|
|A|创建区域|添加一个城市区域|
|B|删除区域|删除当前选中的城市区域|
|C|清除所有区域|清除所有城市区域|

#### 创建和编辑区域

点击按钮“创建区域”，然后在画布左键选择创建区域的位置。

![PixPin_2026-11-16_15-13-40-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/HtTVjPixPin_2026-11-16_15-13-40-ezgif.com-video-to-gif-converter.gif)

拖动区域中心可移动区域位置，拖动边缘端可编辑区域轮廓。

![PixPin_2026-11-16_15-13-40-ezgif.com-video-to-gif-converter (1).gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/g2yRTPixPin_2026-11-16_15-13-40-ezgif.com-video-to-gif-converter%20(1).gif)

---

#### 城市区域参数

选择城市区域后，在【功能与参数区】的详情参数部分可设置生成城市区域的参数效果，具体说明如下：

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/YD791image.png)

|参数名称|功能说明|
|:-:|-|
|道路避让外扩宽度(厘米)|石头/植被避让城市区域道路时足迹的外扩余量(单位:cm)|
|建筑避让外扩宽度(厘米)|石头/植被避让城市区域建筑时排除矩形的外扩余量(单位:cm)|
|外圈控制点数量|画布中对应区域的外圈闭合样条的控制点数量|
|内圈控制点数量|画布中对应区域的内圈闭合样条的控制点数量，勾选参数【显示内圈】时生效|
|显示内圈|勾选后画布中对应区域显示内圈|
|道路模型|生成城市区域的道路模型|
|道路模型前向轴|生成道路时对应模型的前方向轴向|
|全局密度|道路生成密度|
|道路宽度(米)|生成道路的宽度(单位:m)|
|住宅区像素数(红色)|暂不支持|
|房屋像素数(绿色)|暂不支持|
|商业区像素数(蓝色)|暂不支持|
|工业区像素数(品红色)|暂不支持|
|建筑描述|生成城市区域时建筑风格将按照建筑描述生成|
|建筑原点贴地|勾选后生成建筑的原点贴近地面|
|允许建筑缩放|勾选后将按照下方配置生成范围内随机大小的建筑|
|匹配建筑最小缩放|生成建筑的最小缩放倍率，勾选【匹配建筑最小缩放】时生效|
|匹配建筑最大缩放|生成建筑的最大缩放倍率，勾选【匹配建筑最小缩放】时生效|
|允许调整地形|生成城市区域时是否拉平道路与建筑所在区域的地形(贴地嵌入)|
|边缘过渡宽度(米)|城市区域找平的边缘渐变宽度(单位:m):区域内完全拉平，渐变带在区域外沿此宽度平滑过渡回原地形|

---

### 生成AI地形候选图

> 候选图生成时间约1~2分钟，需耐心等待

完成地形、道路和区域规划后，点击按钮“生成AI地形图”。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/HCpyNimage.png)

生成地形图期间：

- 请勿关闭工具窗口
- 底部文字提示“正在生成AI地形图”
- 如需终止当前任务，可点击按钮“取消”

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/ghihHimage.png)

生成完成后，底部文字出现相关提示，且右侧会显示AI候选图。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/acZJ6image.png)

点击页签“AI地形图”可详细查看候选图，可点击右侧其他候选图进行切换。

![PixPin_2026-11-17_16-26-54-ezgif.com-video-to-gif-converter.gif](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/9w2UTPixPin_2026-11-17_16-26-54-ezgif.com-video-to-gif-converter.gif)

---

### 通过候选图生成三维场景

AI地形图生成完毕后，点击右侧任意候选图（蓝色边框表述当前候选），点击按钮“生成3D场景”，编辑器将会根据该候选图及相关配置，在关卡内生成地形。若对当前生成的场景不满意，可在场景生成完毕后，重新选择候选图，再次点击按钮“生成3D场景”，重新生成3D场景。

![AI地形2-第 6 页.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/XfpSrAI%E5%9C%B0%E5%BD%A22-%E7%AC%AC%206%20%E9%A1%B5.drawio.png)
![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/EMZQvimage.png)

---

### 取消和重新生成

#### 取消生成

生成任务进行中时，可以点击底部的“取消”按钮。

取消后可以：

- 修改2D画布
- 调整参数
- 重新生成AI候选图
- 重新选择候选并生成三维场景

---

#### 重新生成建议

- AI候选结构不理想：优先修改2D画布
- 地形整体效果合适但细节不理想：调整参数后重新生成
- 道路位置不理想：返回道路模式修改曲线
- 城市区域结果不理想：清除生成结果并重新调整城市区域

<br>

## 使用建议

1. 先画大结构，再处理细节：先确定山地、水域和平原，再添加道路与城市区域
2. 第一次使用保留默认参数：完成一次完整生成后再逐项调整
3. 道路控制点不宜过多：较少的控制点更容易得到平滑道路
4. 重要结构画得更明显：过窄或过小的区域可能在 AI 生成时被弱化
5. 一次只调整少量参数：便于判断是哪一项设置影响了结果
6. 生成前检查候选图：三维场景会使用当前选中的候选图
7. 留意底部状态栏：状态栏会提示当前是否正在生成、已经完成或发生错误

<br>

## 常见问题

### Q1：点击生成3D场景后提示没有图片

原因：还没有成功生成并选择 AI 候选图。

处理方法：

1. 点击生成AI地形图
2. 等待右侧出现候选图
3. 选择一张候选图后再点击生成3D场景

---

### Q2：AI候选图与2D画布差异较大

可以尝试：

- 简化过于细碎的地形区域
- 增大重要区域的绘制面积
- 减少过于密集的道路控制点
- 确保水域边界清晰
- 调整后重新生成候选图

---

### Q3：道路被地形遮挡

可以尝试：

- 开启道路贴地
- 开启地形适应道路高度
- 增加道路周围的地形适配宽度
- 检查道路控制点是否位于异常高度区域

---

### Q4：道路悬空或转弯不自然

可以尝试：

- 减少不必要的控制点
- 调整道路方向控制柄
- 检查道路贴地参数
- 避免连续设置过急的转弯

---

### Q5：石头、草或树木太多

在地形的详细参数中降低对应密度或增加间距，然后重新生成场景。

---

### Q6：生成时间较长

生成时间会受到候选数量、地形大小和场景复杂度影响。请观察底部状态提示，不要连续点击生成按钮。

---

### Q7：内容不可用或安全检查失败

修改画布中可能存在问题的区域后重新生成。如果多次失败，可以关闭工具后重新打开再试。

<br>
