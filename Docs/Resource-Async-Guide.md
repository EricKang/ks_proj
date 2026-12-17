# Addressables 资源加载约定

## 资源目录与启动

编辑器菜单 Tools → Addressables → Configure Remaining Runtime Resources 会重新生成 Runtime_Content、RuntimeAssetCatalog.json、RuntimeLua.json 和 Resources 对应的 Addressables 副本。新增 AB_Datas 资源、改动别名 JSON 或新增 Resources 资源后，先执行该菜单，再重建 Addressables 内容。

Lua 源文件导入会自动更新 Runtime/Lua 包。发布前仍需执行配置菜单并构建内容。生成目录及其 meta 随客户端代码提交；大型 RuntimeLua.json 使用 Git LFS。StreamingAssets 与构建产物不提交。

启动场景使用 hotupdate。GameManager 异步完成 RuntimeAssets.Initialize 后再启动 Lua 和业务场景。Lua require 同步解析已经在内存中的模块，不再打开磁盘文件或同步读取 Bundle。

## C# 内容资源

```csharp
RuntimeAssets.Load<AudioClip>(
    this, "voice", RuntimeAudio.Path("Voice", voiceName),
    clip => {
        source.clip = clip;
        source.Play();
    },
    error => Debug.LogError(error));
```

owner 必须是有效 Component。相同 owner/slot 的新请求使旧请求失效。成功、失败以及缓存命中回调均延后执行；对象销毁后不再回调。不要用空回调占位后在下一行读取资源。

资源引用由 owner 持有。若预制体实例或子 AudioSource 的生命周期超过加载发起者，用 RuntimeAssets.Retain(instance.transform, prefab) 或 RetainAudio(source, clip) 转移一份引用。销毁最后持有者后释放句柄。Cancel(owner, slot) 取消该槽；ReleaseOwner 取消该对象全部请求并释放引用。

RuntimeAssets.GetCached 与 RuntimeResourceCache.Load 只允许访问已完成异步预加载的资源。不要用它们作为新的资源加载入口。RuntimeResourceCache 的 AssetDatabase/Resources 回退仅服务非 Play 模式编辑器预览。

## Lua 内容与界面

UI 继续使用各模块 preload / afterpreload 和已有 AsyncUI 约定。New 的加载完成回调中执行调用方隐藏与后续操作。不要在 New 返回后假定视图已经完成初始化。

```lua
local A = require("Utils.AsyncUI")
A.run(function()
    require("Utils.LuaResManager"):loadBg(bgId, function(prefab)
        local background = newObject(prefab)
        -- 依赖真实预制体的初始化放在这里
    end)
end)
```

loadBg/loadCommonRes 保持回调式 API。现有可挂起的 AsyncUI 业务 action 会按原顺序等待。使用 newObject 保持资源持有与视图绑定。

Spine 继续返回没有骨骼、贴图的稳定占位对象，填充完成后保持对象与 SkeletonAnimation 引用，并恢复最新动画及循环状态。Sprite 和 Effect 使用现有空图/空节点封装及完成回调。

剧情转场使用 runSpriteSequence；遮罩纹理赋值后恢复这个协程。不要在该原生剧情协程里直接调用只接受 AsyncUI 协程的 await。

## 音频与场景

LuaResManager:PlayVoice(name, onstarted, onfinished) 在真正开始时提供时长。需要根据时长设置字段或定时操作的代码放进 onstarted；需要等待结束的逻辑使用 onfinished。旧 PlayVoice 的同步返回值维持 0，不能表示异步加载后音频的真实时长。

BGM 等待加载后换曲，旧曲的淡出期间保留旧引用。剧情循环音效每个 id 使用独立对象和请求槽；停止时取消待完成请求，淡出完成才销毁正在播放的对象。

场景通过 LuaFramework.RuntimeScenes.Load(name) 切换；内容场景由 Addressables 提供，只有 hotupdate 作为内置启动场景。不要重新添加 SceneManager.LoadScene。

## 本地配置

FileUtil.LoadFile 保留回调接口，由 RuntimeTextFiles 的 Addressables Provider 异步读取本地持久目录。可选文件不存在时返回空文本；业务解析仍由原调用方负责。缓存 getter 只读已完成的文本。

该 Provider 不负责远程目录、账号鉴权、版本发布或浏览器存储同步。网页版本仍需单独验证 Lua/WASM 与持久化实现。

## 验证

资源专项脚本为 tools/Tests/Run-RuntimeResources.csx；UI 的既有入口见 tools/Tests/README.md。先在 hotupdate 进入正常登录页运行资源专项，再点击正常登录按钮进入主界面运行 UI 测试，各组等待通过后继续。不要同时手动操作界面。
