# SkeletonGraphic 异步 Spine 修复

2026-12-18，Unity 6000.3.29f1，hotupdate。

## 问题

UltCloseUp.Show 调用 newSpine("skill", "10010") 时，FgSpine_hexie/SkillSpine10010.prefab 没有进入空 Spine 目录。原目录生成器仅识别 SkeletonAnimation，而该预制体使用 SkeletonGraphic；目录未命中后旧入口读取 RuntimeAssets.GetCached，因未预加载而抛异常。

## 修改

- SpineAddressablesSetup 同时收集 SkeletonAnimation 和 SkeletonGraphic；目录从423个增加至582个，补齐159个UI Spine。
- AsyncSpineCatalog 创建不引用真实骨骼数据、图集或贴图的 SkeletonGraphic 占位组件。
- SkeletonGraphic 增加可选的延迟初始化，复用 Skeleton 和 AnimationState。加载期间不更新网格；回填后保持最新动画、循环状态、TrackEntry、播放速度与事件订阅。普通同步创建的组件保持原有路径。
- AsyncSpineInstance 在原 GameObject 和组件上回填数据、材质并初始化网格。JButton 与教程调度保持原样。

## 复测

在hotupdate正常登录页运行 tools/Tests/Run-SkeletonGraphic.csx。脚本逐个验证159个真实资源：空占位、异步完成、隐藏对象完成、引用稳定、连续设置后的最新动画与循环/速度、网格与纹理；另测原Lua newSpine技能路径、回调次数、取消释放和原SkeletonAnimation路径。

Fast模式：958项通过。Fast与Packed的通用资源专项均61项通过，资源释放后Spine句柄0。当前Console错误0。
Packed模式：同样159个资源、958项全部通过。SkillSpine10010挂载到真实Canvas后生成2032个顶点，纹理qinshihuang，Spine/SkeletonGraphic (Premultiply Alpha)着色器可用。

没有进行购买、抽卡、账号进度重置或后台配置修改。
