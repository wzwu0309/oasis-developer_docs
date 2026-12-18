---
title: "Task事件"
path_hash: "f1L4nz4R"
category: "wiki"
breadcrumb: "进阶内容 / GamePlay系统 / 技能系统 / 技能编辑器2.0 / Task事件"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=f1L4nz4R"
---

# Task事件
开发者可为Task添加其支持的事件，每个事件仅与添加它的Task关联，并在该Task产生对应效果时触发。
Task事件适用于技能Task产生的附带条件的效果，例如近战攻击命中目标后触发震屏，或抛体命中目标后为自身叠加额外攻击力。
> 例如，在某个近战攻击Task的【Task事件】中添加命中事件后，该事件只与这个Task关联。并非所有近战攻击命中目标都会触发该事件，只有这个Task命中目标时，才会触发这里配置的命中事件。


<br>

## 创建Task事件
1. 在技能编辑器中打开已创建的技能。
2. 在【状态列表】中选中需要配置的技能动作。
3. 在 SkillSequence 的 Tasks 轨道中选中需要添加事件的Task。

![创建.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/eGq6B%E5%88%9B%E5%BB%BA.png)

在``SectionDetail``中找到【Task事件】面板，其中会列出当前Task支持添加的事件。点击对应事件的【添加】按钮，即可创建该Task事件，并在右侧【细节（Details）】面板中显示其配置。

事件添加后，对应位置会显示【跳转】和【删除】按钮：

- 【跳转】：跳转到【细节（Details）】面板并显示已添加Task事件的配置。
- 【删除】：删除已添加的Task事件。

在Task事件的配置中，点击【来源Task】旁的定位按钮，可快速跳转到该事件所属的Task。

![ScreenShot_2026-10-13_093820_998.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/1ttxsScreenShot_2026-10-13_093820_998.png)
![跳转.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/nbsn9%E8%B7%B3%E8%BD%AC.png)

>Task事件节点的使用方式和全局事件节点相同：[全局事件节点](https://developer.gp.qq.com/wikieditor/#/catalog/20152) 

<br>



## 支持事件


|任务（Tasks）| 支持事件 | 事件说明 |
|-|-| - |
|近战攻击|近战攻击命中事件 近战攻击击杀事件|当前Task造成的近战伤害如果命中了目标，则会触发对应事件。当前Task造成的近战伤害如果击杀了目标，则会触发对应事件。|
|造成伤害|造成伤害击杀事件|当前Task造成伤害击杀了目标，则会触发这里的事件节点。|
|发射抛体|发射抛体命中目标事件|当前Task发射的抛体如果命中了目标，则会触发该事件。|
