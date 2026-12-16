# Spine 异步加载

外部 Spine 预制体通过 Addressables 加载。客户端创建统一使用 newSpine，旧的 LoadHomeFg、LoadBattleHero、LuaResManager 入口保留兼容。

## 统一创建入口

    local go = newSpine("home", fgName)
    local battleGo = newSpine("battle", heroId)
    local skillGo = newSpine("skill", heroId)
    local roomGo = newSpine("room", heroId)

返回的是实例，不是预制体；调用方不要再 newObject/Instantiate。

    local go = newSpine("home", fgName, function(instance)
        -- 立即执行：设置父节点、位置和显示顺序
    end, function(instance)
        -- 资源完成后执行：需要真实骨骼数据的业务
    end)

第三个参数 oncreated 收到与返回值相同的对象；第四个参数 onloadcomplete 在异步加载完成后收到该同一对象。创建集中在 AsyncSpineFactory.Create；旧的调用点不再分别加载后复制。
## 对象和播放状态

实例化后立即获得空的 SkeletonAnimation、Skeleton 和 AnimationState，不携带 SkeletonDataAsset、骨骼、材质或贴图。下一帧开始异步加载资源，资源完成后在原组件上初始化，不把调用方持有的 Spine 实例换成另一个对象。

加载期间可以继续调用原来的动画接口：

    local spine = go.transform:GetChild(0):GetComponent("SkeletonAnimation")
    spine.state:SetAnimation(0, "idle", true)
    spine.state:SetAnimation(0, "attack", false)

后一个 SetAnimation 覆盖前一个；资源完成后立即播放 attack，循环状态为 false。加载期间不会推进动画计时，也不会提前触发虚假的动画完成事件。AddAnimation 队列、TrackEntry 的循环设置和事件订阅保留。

调用方预先设置的根节点位置、Spine 颜色、朝向和排序不应被资源填充覆盖。

如果操作需要真实骨骼数据，可以显式等待：

    LuaFramework.AsyncSpine.WhenReady(go, function()
        -- 需要完整骨骼数据的操作
    end)

## 资源和特效

Tools > Addressables > Configure Async Spine 扫描 AB_Datas 中含 SkeletonAnimation 的预制体，维护 Spine_Async 分组及 AsyncSpineCatalog.json。目录只记录层级和组件布局，不引用骨骼资源、材质、图集或贴图。

含 Spine 的粒子组合特效通过异步准备完整预制体后再执行原加载回调，保留 Unity 原生粒子配置和层级。此时还没有任何 Spine 实例引用交给调用方。生成的特效实例持有自己的资源引用；预制体缓存随原有 ClearAllAB 流程清理。

独立角色实例销毁后释放对应 Addressables 句柄。加载期间销毁对象会取消后续填充和回调。

## 验证入口

在非运行状态调用 AsyncSpineRegression.PrepareFixtures() 生成测试动画名；从 hotupdate 进入 Play Mode 后，执行 Tools > Addressables > Validate Async Spine。报告保存到 MigrationBackup/AsyncSpine/runtime-validation.txt。

测试覆盖空实例、预加载期间连续切换动画、最新动画及循环状态、对象和动画状态引用、事件触发次数、位置/颜色/朝向/排序、粒子组合特效和句柄释放。Addressables 构建产物与 StreamingAssets 均不提交。
已验证：Unity 6 编译通过、928 个运行时 Lua 文件语法通过、53 项代表性运行检查通过，正常登录进入 MainScene 后 Spine 加载完成且控制台错误数为 0。本轮运行检查使用 Addressables Asset Database 模式，尚未验证全部 Spine 的打包资源和 WebGL 构建。
