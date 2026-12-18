# UI 异步加载回归

先在 Unity 打开 hotupdate，使用正常登录按钮进入主界面，关闭自动弹出的签到窗口。检查 Console 与 loading；运行时不要同时操作游戏。

不需要 Node 或 luaparse。用 Unity CLI 执行 csx 文件中的 C#，例如 PowerShell：

```powershell
unity command script eval --project-path "项目绝对路径" --code (Get-Content -Raw "tools/Tests/Run-UIAsyncCore.csx") --json
```

每组执行后，用 Read-UIAsyncStatus.csx 查看结果，等待对应状态为 passed，再运行下一组：

1. Run-UIAsyncCore.csx：临时空对象和真实 Addressables 资源；验证引用、回调、取消、生命周期、延迟协程、共享资源引用及初始化排队。结束销毁测试对象。
2. Run-UIAsyncCatalog.csx：逐项异步读取当前资源目录，取 prefab 后释放，不实例化业务界面。
3. Run-UIAsyncPreload.csx：逐个模块加载 preload 声明，验证完成后取消并释放；不执行 afterpreload / 业务构造。
4. Run-UIAsyncMenus.csx：主菜单页面打开、返回各两轮。需要开放相应功能的本地账号；不执行抽卡、购买或领取按钮。

预加载脚本兼容返回全局类的旧模块。脚本仅用于开发环境；与游戏运行时代码分开，不被打包。

完整覆盖、缺口和实际运行结果见 Docs/UI-Async-Test-Matrix.md。资源/预加载通过不等于所有业务交互通过。

Run-UIAsyncExtraMenus.csx 验证抽卡页面（不抽取）和玩家信息各两轮；Run-UIAsyncShopTabs.csx 在商店已打开时验证分类及子分类，结束自动返回。额外页面使用 menus 状态，商店使用 shop 状态；请逐组运行。

资源加载迁移新增 Run-RuntimeResources.csx（在正常登录页启动专项）和 Run-RuntimeAudio.csx（BGM 播放、换曲和取消），详见 Docs/Resource-Async-Test-Matrix.md。

特效坐标回归：Run-EffectTransformParity.csx 对比迁移前后的子弹/爆点对象池；Run-EffectExtractionParity.csx 检查提取内部特效后的变换与随机旋转。先等待前一组结束再运行下一组，详见 Docs/Effect-Transform-Regression.md。
