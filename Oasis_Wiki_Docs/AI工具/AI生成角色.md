---
title: "AI生成角色"
path_hash: "lyiw5KKq"
category: "wiki"
breadcrumb: "AI工具 / AI生成角色"
source_url: "https://developer.gp.qq.com/oasiswikiweb/#/index?path_hash=lyiw5KKq"
---

# AI生成角色

AI生成角色功能允许开发者通过输入关键词并导入风格图片，帮助开发者快速生成可供直接使用的角色模型与外观贴图。

> 目前仅支持生成骨架类型为“主角骨架”的角色，暂不支持其他骨架类型

<br>

## 操作步骤

### 生成角色模型

在编辑器主界面的工具栏，点击打开【AI协作】窗口，选择【AI生成角色】进入角色生成界面。

![ai生成角色.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/lwubiai%E7%94%9F%E6%88%90%E8%A7%92%E8%89%B2.drawio.png)

上传风格图并输入提示词后，点击“生成预览”。

![ai生成角色-第 2 页.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/EqsXPai%E7%94%9F%E6%88%90%E8%A7%92%E8%89%B2-%E7%AC%AC%202%20%E9%A1%B5.drawio.png)

角色模型的生成需要一定时间，可从历史记录查看生成进度，尚未完成的任务会显示“生成模型中”。

![企业微信截图_17875630988791.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/oKhEn%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_17875630988791.png)

已生成完毕的模型会提示“已生成模型”，选择对应历史记录后点击“下载”即可将角色模型资源保存至本地。

![ai生成角色-第 3 页.drawio.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/RNji0ai%E7%94%9F%E6%88%90%E8%A7%92%E8%89%B2-%E7%AC%AC%203%20%E9%A1%B5.drawio.png)

---

### 配置角色模型

首先将先将模型Lod0以及所有纹理贴图导入工程。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/8QpSjimage.png)
![企业微信截图_1787567049659.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/I9l0Z%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_1787567049659.png)

导入模型期间，骨架选择“主角骨架”，勾选【导入动画】，最后点击“导入所有”。

![企业微信截图_1787641854713.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/vUh2F%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_1787641854713.png)

创建一个材质实例，父级选择“通用物件（Spline）”，按下图所示，在对应属性引用对应纹理贴图并保存。

|属性|引用贴图名称|
|:-:|:-:|
|Albedo|base_color_out|
|Normal|normal_out|
|RoughnessMetallicAoEmissive|Baltic_Erangel_road2V_RMA|

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/PkMHhimage.png)

打开模型Lod0并挂载材质实例。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/PB2mIimage.png)

最后从属性【LOD导入】中选择“导入LOD层级 X ”，分别导入模型 Lod1 和 Lod2，完成角色模型的配置。

![image.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/bOPyPimage.png)

---

### 使用角色模型

以下以替换玩家模型为例，相关代码如下：

```lua
-- UGCPlayerPawn.lua部分代码

function UGCPlayerPawn:ReceiveBeginPlay()
    UGCPlayerPawn.SuperClass.ReceiveBeginPlay(self)
    -- 设置玩家的LOD模型
    self.timer = Timer.InsertTimer(1, function ()
        UGCPlayerPawnSystem.ChangeAvatarMesh(self, UGCGameSystem.GetUGCResourcesFullPath('Asset/Blueprint/NewFolder/lod0.lod0'),true)
    end)
end
```

最终画面效果如下：

![企业微信截图_17875766392005.png](https://cgugc-video-test-1258633575.cos.ap-shanghai.myqcloud.com/wiki_picture/IisJC%E4%BC%81%E4%B8%9A%E5%BE%AE%E4%BF%A1%E6%88%AA%E5%9B%BE_17875766392005.png)
