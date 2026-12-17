# 资源异步迁移回归记录

日期：2026-12-17。Unity 6000.3.29f1，Windows 编辑器，hotupdate 启动，本地 ks_ 服务。内容构建目标为 Windows；本记录不代表已构建 Windows Player 或 WebGL Player。

## 已验证

| 检查 | 最终结果 |
|---|---|
| C# 编译 | 通过，0 编译错误 |
| Lua 原生语法检查 | 997 个打包模块，0 错误 |
| Addressables 内容构建 | 通过，560.1108663 秒；输出 Library/com.unity.addressables/aa/Windows/settings.json |
| 启动目录 | 5,564 个条目、64 个预加载条目；启动 Lua 包含 997 个模块 |
| 打包模式资源专项 | 61 项检查通过，0 失败 |
| BGM 专项 | 5 项通过：延后开始、真实播放、淡出中重播、快速换曲最新请求生效、加载中停止 |
| 正常登录 | Fast 与 Packed 均通过；点击正常登录按钮和本地服务器按钮进入 MainScene |
| 场景往返 | MainScene → LoginScene → 正常登录 → MainScene，通过，场景加载状态恢复空闲 |
| UI 加载器 | 40 项通过（Packed） |
| UI 资源目录 | 189 个通过（Packed） |
| UI preload 声明 | 132 个模块通过（Packed） |
| 主菜单、额外入口、商店 | 主菜单 40、额外入口 8、商店分类 14 项通过（Packed） |
| 最后运行 Console | 运行错误 0，加载计数 0，主界面恢复 |

资源专项先在 Fast 模式验证 55 项，随后补充持有者复用和旧 Spine 接口等边界；上表的 61 项最终结果来自 BuildScriptPackedPlayMode，而非 AssetDatabase 模式。

## 专项覆盖

- 回调在缓存命中与失败时也延后；重复请求、清空后复用、对象销毁、隐藏对象加载均有检查。
- 实例与音频子对象保留引用，最后持有者销毁后归还句柄。
- Lua loader 使用同一份内存字节数组，包含编辑器绝对脚本路径兼容。
- 旧 Spine 接口立即提供空对象与稳定状态引用，真实数据填充后引用保持。
- 实际战斗背景、英雄静态展示、剧情遮罩读取与协程恢复；旧遮罩不能覆盖新请求。
- 实际图集异步生成子 Image；销毁加载组件后 Sprite 仍有效。
- 2DxFX 与 Camera Filter 的代表组件初始化。
- 本地配置文件存在/不存在、回调延后、句柄释放、关闭时取消待执行回调。
- 实际语音时长、播放开始和结束各一次、停止后不再触发旧回调。
- 两个剧情循环音效同时加载，互不覆盖；停止待加载音效后不会恢复播放。
- BGM 修复并回归：Stop 淡出尚未完成时重播同曲；旧淡出被取消，不影响新请求。

## 复现入口

先启动 hotupdate，到正常登录页后运行：

- tools/Tests/Run-RuntimeResources.csx：启动资源专项，结果保存在 MigrationBackup/AsyncResources/runtime-tests.json。
- tools/Tests/Run-RuntimeAudio.csx：执行 BGM 异步播放与取消测试，结果保存在同目录 runtime-audio-results.txt。

然后点击正常登录按钮进入主界面，按 tools/Tests/README.md 运行各组 UI 回归。各组串行执行，完成后再继续；测试时不要同时手动操作界面。

打包验证前先执行 RuntimeAddressablesSetup.Configure，构建 Addressables 内容，再按类型选择 BuildScriptPackedPlayMode。不要假设 DataBuilders 列表中某个固定数字必然对应 Packed Play。日常开发使用 BuildScriptFastMode 也会走 Addressables API。

## 范围限制

本次覆盖资源加载、生命周期和所列界面流程，没有穷举每个页面的所有业务组合、完整战斗通关或完整剧情。测试没有执行付费购买或实际抽卡操作。

原项目仍存在第三方弃用 API、部分旧特效缺失脚本等警告；编译通过和当前运行错误为零不表示警告全部消除。Inspector 图标、第三方独立示例和 Unity 自动导出绑定不属于 hotupdate 业务资源入口，静态命中明细见 Resource-Loading-Candidates.csv。

WebGL/WASM 的 Lua 运行库、浏览器文件系统和目标平台构建需要另行验证；本次资源迁移不据此宣称网页端已能运行。
