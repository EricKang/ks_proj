# 资源加载迁移复查

日期：2026-12-17。迁移前基线：6dc6324343025a66419755f8a13532241082e978。

hotupdate 游戏流程中本次排查的资源入口已统一接入 Addressables 异步方案。UI、Spine、Sprite、Effect 沿用已有封装；此次补齐背景、剧情纹理、音频、场景、Lua、配置和旧资源接口。运行时缓存访问不会同步读取磁盘，缺少预加载时直接报告调用错误，不再回退到旧 AssetBundle 或 AssetDatabase 加载。

## 本次迁移

| 类别 | 当前入口与行为 |
|---|---|
| 启动 | GameManager 等待 RuntimeAssets.Initialize；通过 Runtime/Catalog 异步获取目录与必要启动资源。 |
| Lua | 997 个 Lua/ToLua 模块打包为 Runtime/Lua，启动时异步预取。之后 require 仍保持原语义，从内存 byte[] 读取。 |
| 战斗背景、通用预制体 | LuaResManager.loadBg/loadCommonRes → AsyncUI.loadContent，等待 Addressables 完成再执行原回调。 |
| 剧情遮罩 | RuntimeMaterialTexture 异步获取纹理，赋值后恢复剧情协程；重复请求取消旧回调，材质销毁释放引用。 |
| BGM、音效、语音 | RuntimeAssets/RuntimeAudio 按 owner 和请求槽管理异步加载；语音在开始回调提供时长，结束回调只执行一次；循环音效各自持有请求与资源。 |
| 场景 | RuntimeScenes.Load → Addressables.LoadSceneAsync；切换排队并释放旧场景句柄。hotupdate 保留为玩家启动场景。 |
| 配置 | FileUtil.LoadFile → 自定义 Addressables Provider，异步读持久目录，回调延后且释放句柄；同步兼容 getter 只读已完成缓存。 |
| 旧框架 | ResourceManager、PanelManager、SoundManager、AssetMgr 的异步方法转入统一入口；同步方法仅保留已加载缓存/空 Spine 模板访问。 |
| 英雄静态展示 | LoadFgHeroSelectAysn 修正为真实异步加载 HeroSelect，包括可用的 hexie 变体，不再通过同步方法取值。 |
| 第三方特效 | 2DxFX、Camera Filter Pack、EasyTouch、scan 的组件资源从异步启动缓存读取，初始化等待缓存就绪。组件中的 UNITY_EDITOR 运行代码也已覆盖。 |
| 图集 | LoadAtlas 异步读取 Sprite 列表；生成的子对象分别持有句柄。 |

当前目录包含 5,564 个资源条目、64 个启动预加载条目（包括 Lua 包）。目录由 RuntimeAddressablesSetup 生成，复用已有 UI/Spine/Sprite/Effect 地址。

## 剩余搜索命中的含义

Resource-Loading-Candidates.csv 是迁移后重新扫描的结果，记录当前文件和行号。它不再是迁移前的待办列表。

- 编辑器 Inspector 图标与非 Play 模式预览保持编辑器加载方式。
- ToLua 自动生成的 Unity API 绑定保留原 API；绑定存在不代表游戏主动调用它。
- 第三方 Examples/Example 独立示例未接入 hotupdate 运行链。
- LuaFileUtils/LuaResLoader 的旧调试分支只在非 Play 模式使用；Play 模式先返回启动预取的脚本。
- Lua 事件库和 DOTween 的 WaitForCompletion 与 Addressables 句柄同步等待无关。
- 日志、存档写入、压缩工具、编辑器生成目录不属于游戏内容加载。

未发现 hotupdate 业务链继续直接使用 Resources.Load、AssetBundle.LoadFromFile/LoadAsset 或 SceneManager.LoadScene 的资源读取路径。静态扫描不能替代所有业务分支的实际运行；已覆盖与未覆盖范围见 Resource-Async-Test-Matrix.md。

本次完成的是资源加载迁移，不代表 Lua 原生插件已经支持 WebGL/WASM，也未将本地持久化配置的 Provider 当作远程热更新发布系统。
