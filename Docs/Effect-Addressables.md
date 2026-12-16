# 特效 Addressables 异步创建

统一入口立即返回空的 GameObject 根节点。根节点只有 Transform（UI 使用 RectTransform）及加载生命周期组件，没有渲染器、粒子或骨骼。Addressables 加载原始完整预制体后，将真实实例挂到这个根节点下面，不替换调用方持有的 GameObject/Transform。

```lua
local root = newEffect("buff", buffName, function(root)
    -- 立即执行：持有指针、设置父节点、位置、缩放、可见性和层级。
    self.effect = root
    root.transform:SetParent(self.transform)
    root.transform.localPosition = Vector3.zero
    root.transform.localScale = Vector3.one
end, function(root, effectObject)
    -- 加载后执行：组件、内部节点、粒子、动画等业务。
    local fx = effectObject:GetComponent("BuffFx")
end, function(root, message)
    -- 可选加载失败处理。失败根节点会清理，不会运行成功回调。
end)
```

种类：buff 对应 SkillFx/Buff/buff_{id}；weather 对应 SkillFx/Weather/{id}；skill 对应 SkillFx/{path}；path 接受 AB_Datas 相对路径或完整 Assets 路径，可带 .prefab。

后续需要操作已持有的根节点时，使用 whenEffectReady(root, function(root, effectObject) ... end)。组件和内部节点属于 effectObject，位移、缩放、缓存和销毁仍以 root 为准。源预制体的根层级、默认变换和 UI 布局由轻量目录提供；真实子实例的本地位置/旋转/缩放归零/单位化，避免重复应用源根变换。

setLayer(root, layer, true) 会记录加载期间的递归层级设置，在子实例到位后应用。加载中或从未激活过的根对象销毁，都会取消回调并释放资源。真实特效根节点自动销毁时，空根对象也会清理；真实根自行停用时同步停用外层根对象，便于原有缓存复用。

需要只留下特效内部某个节点时，keepEffectChild(root, child) 将该节点保留在原根下面并清理剩余载荷，根对象继续持有 Addressables 句柄。不要把子节点移到外面并提前销毁资源所有者。

已迁移的入口包括 Buff、地形/预警/障碍物、天气、技能主体、战斗技能预加载、取出的飓风/命中特效、教程动画和抽卡过渡特效。LuaResManager:loadBuffRes、loadBuffWeather、loadSkillPrefab 保留为新工厂的兼容入口，回调收到实例而不是待实例化的 prefab。

技能保留原根对象作为公开 transform 和缓存对象。SkillBase 在载荷到位后初始化 SkillFx，WhenReady 再执行依赖组件/内部节点的派生构造业务及开始播放。FindTransform/FindChildObject 查找真实载荷；位移与协程继续使用原根对象。Bullet/Bust 池的模板也放在所属特效下面，避免父特效销毁后遗留没有资源持有者的模板。

Tools > Addressables > Configure Async Effects 维护 739 个资源的目录与 Effects_Async 分组。已有 Spine 组合特效复用原地址和分组，避免破坏 Spine 目录。新增或修改资源时，先更新 Spine 配置，再更新特效配置。

验证：Unity 6 编译成功、928 个运行时 Lua 文件语法通过、54 项代表性运行检查通过。Lua 验证空根返回/固定指针、真实子实例及组件回调、缺失特效的失败回调、普通攻击与依赖 Act/5 的技能构造、抽卡过渡回调及资源释放。

本轮运行验证使用 Addressables Asset Database Play Mode；没有验证全部特效打包产物或 WebGL 构建。StreamingAssets 与构建输出不提交。
