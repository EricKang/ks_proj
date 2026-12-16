# Unity 6 WebGL / Lua / Addressables 迁移建议

日期：2026-12-16。
状态：代码审查与迁移设计已完成；本文没有宣称 Lua WebGL 插件已编译、Addressables 已接入或浏览器游戏已运行。
目标：保留 Lua 业务规则，以尽量少的改动实现异步资源加载与网页运行。

## 已核实的项目情况

- Unity 编辑器为 6000.3.29f1。
- 当前 F:/Unity63/Editor/Data/PlaybackEngines/WebGLSupport 不存在，尚缺配套 WebGL 编译工具链。
- Packages/manifest.json 尚未引入 Addressables。
- 当前 Lua 绑定是 ToLua，LuaDLL.cs 标记版本 1.0.7.386。WebGL 没有走 __Internal 静态链接分支。
- LuaManager 会加载 pb、lpeg、cjson，以及用于调试的 LuaSocket；这些 native 调用需要逐一核对。
- ResourceManager 已有协程与 LoadAssetAsync，但 ProviderService/AssetMgr 仍有同步读取路径。不能简单概括成全项目只有同步加载。
- LuaResManager.loadRes 在编辑器路径同步执行回调。部分构造器在回调之外继续使用回调内赋值的 self.transform，例如 ShopControllerLayer.New；直接延迟回调会产生空引用。
- 本次静态扫描（不包含 StreamingAssets 镜像）：LuaResManager:loadRes 199 处，LoadAbSprite 59 处，LoadHomeFg 11 处，LoadBattleHero 7 处。它们只是四类调用的计数，不是完整迁移工作量。
- 本地启动的 ReleaseEN/websocket/TcpServer.js 使用 Node net；网页需要真正的 WebSocket 接入或协议网关。

## Lua 方案

首选评估保留当前 ToLua C# API 与生成绑定，使用兼容 Lua 5.1 的解释器及匹配的 ToLua C 源码编译 Web 原生插件。
Lua 解释器、ToLua 桥接、实际使用的 cjson/bit/pb/lpeg 等模块应静态链接进 Unity 的 Wasm。保留源码版本、许可证和可重复构建脚本。
使用当前 Unity 自带的 Emscripten，不能直接复用旧 Unity 的 .bc 或其他项目的预编译库。需要核对所有 P/Invoke 导出符号、调用约定、整数/浮点转换和 AOT 回调。
Web 平台不依赖 LuaJIT JIT/FFI，Lua 脚本优先发布源码；LuaJIT 字节码不能直接交给普通 Lua 5.1。
LuaSocket 调试连接在 Web 构建中禁用或替换；不能用缺功能的假 socket 实现冒充正常网络。

源码基础：https://github.com/topameng/tolua_runtime
备选：https://github.com/Tencent/xLua （官方列出 WebGL，具有 WebGLPlugins 源码；更换为 xLua 会涉及 LuaState/LuaFunction/绑定和生命周期迁移，改动通常更大）。
https://github.com/luttje/lua-wasm 可构建浏览器 Lua，但单独的 Wasm 解释器不提供本项目现有的 ToLua Unity/C# 桥接，不能直接替换。

第一项验收是实际浏览器中的 Lua/C# 双向调用、require、cjson、bit、整数与异常回传，然后再接业务项目。尚未完成该验收前不承诺 ToLua 1.0.7 与目标工具链直接兼容。

## 最小改动的资源结构

页面/战斗入口
→ 异步准备本模块所需资源
→ 将实际 Unity 对象放入兼容缓存，并持有 Addressables handle
→ 执行原有 Lua 构造与业务逻辑
→ 老 Load* 接口只从已就绪缓存取对象
→ 页面、实例和共享使用者全部结束后释放 handle。

下载完成和对象加载完成是不同的阶段。DownloadDependenciesAsync 只解决下载缓存；入口必须等待 LoadAssetAsync/LoadAssetsAsync 的成功结果再调用原构造器。
缓存取值不能用 WaitForCompletion、忙等或 Task.Wait；WebGL 不支持 Addressables 同步等待。
保留 Object.Instantiate 创建已加载 prefab 的原有方式；这不等于同步下载资源。

建议新增：
- 旧 bundleName/assetName 到 Addressables key 的映射，结合现有 ExportResMapping 生成，处理同名资源。
- 模块资源清单：基础 UI、商店、主界面、战斗等。基础资源常驻，其余资源按模块持有。
- 动态依赖收集：推荐皮肤依据服务器配置，战斗依据双方角色、技能、召唤物、特效、地图与 UI 收集。
- 请求合并、加载失败回滚、页面关闭/切换后的失效标记，防止旧异步结果覆盖新页面。
- 明确资源所有权：兼容缓存、页面实例、共享图集等都结束使用才释放 Addressables handle。
- 缓存缺失时输出精确资源 key 与业务入口，阻止进入未准备完的页面；不能返回 null 隐藏错误。

迁移示意，以下 ResourceGate 是拟新增接口，不是现有代码：

    ResourceGate:PrepareAsync("Shop", dynamicKeys, function(lease)
        local page = ShopControllerLayer:New(parent, onBack, onHome)
        page.resourceLease = lease
    end, onLoadFailed)

旧构造器内部的同步读与回调时序须与兼容层约定一致。不能假设把 loadRes 改成真正异步后，199 个调用点都自动安全。
局部动态加载（换装、滚动列表大图、临时特效）逐项改为回调或 Lua 协程。不把任意 C# 委托回调改成会 yield 的函数。
Lua require 所需脚本在启动前或模块激活前异步准备到内存，使 require 仍同步读取；不要在 require 内发网络请求。
不要启动时把全项目资源全部载入内存。Addressables 不会自动发现 Lua 字符串动态引用的资源，必须纳入清单。

## 执行顺序与验收

1. 安装与 6000.3.29f1 匹配的 WebGL Build Support，完成 Lua 与所需 native 模块的浏览器最小工程。
2. 加入 Addressables 兼容加载层和映射生成器，在编辑器也人为延迟回调以暴露同步假设。
3. 以 hotupdate → 登录 → 主界面 → 推荐商店为首条流程：预加载 UI、图集、推荐立绘，保持业务规则。
4. 迁移一场战斗：先完整收集资源，加载成功后才开始战斗；核对结果、动画、技能和数值。
5. Web 构建资源，部署页面/API/资源的同源代理或 CORS，并接通真正的 WebSocket；生产环境使用 HTTPS/WSS。
6. 测试空缓存与热缓存、慢网络、资源 404、重复点击、加载中退出页面、角色切换、反复进出后的内存。
7. 同时回归 Windows。仅在编辑器通过不能证明 WebGL 可运行。

## 官方依据

- Unity Web 原生插件与工具链匹配：
  https://docs.unity3d.com/6000.3/Documentation/Manual/webgl-native-plugins-with-emscripten.html
- Addressables WebGL 不支持 WaitForCompletion：
  https://docs.unity.cn/Packages/com.unity.addressables@2.2/manual/SynchronousAddressables.html
- 下载依赖：
  https://docs.unity.cn/Packages/com.unity.addressables@2.0/manual/DownloadDependenciesAsync.html
- 异步操作与 WebGL：
  https://docs.unity.cn/Packages/com.unity.addressables@2.2/manual/AddressableAssetsAsyncOperationHandle.html
- 浏览器网络与 CORS：
  https://docs.unity3d.com/6000.3/Documentation/Manual/webgl-networking.html