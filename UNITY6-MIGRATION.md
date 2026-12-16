# Unity 6 升级与本地运行

验证日期：2026-12-16。编辑器版本：6000.3.29f1。

## 已验证结果

- Unity 脚本编译通过，已退出安全模式。
- 从 Assets/hotupdate.unity 启动，完成 Lua 初始化、登录界面、本地区服选择、测试账号登录，并进入新手 BattleScene。
- 本地账号登录接口返回 code=0；TCP 服务连接 Redis，后台定时任务运行。
- Windows 64 位 Player 构建成功：0 个错误，651 个旧插件/API 警告。
- C5 优先队列的排序与重复元素检查通过。

## 下次运行

1. 确保 Docker Desktop 已运行。
2. 执行 ../LocalServer/Start-LocalServer.ps1。
3. 在 Unity 打开 Assets/hotupdate.unity，按 Play。
4. 账号 ks_unity6_test，密码 ks_local_test_123，选择 Local Unity 6。

服务地址与启动/停止方法见 ../LocalServer/README.md。
当前容器：ks_mysql、ks_redis、ks_game、ks_bg、ks_websocket。

## 主要修复

- 用 C5 3.0.0 的 .NET Standard 程序集替换旧 C5，消除重复 IReadOnlyList/IReadOnlyCollection 类型。
- 将旧 Assets/Plugins/UnityPurchasing 插件移到 MigrationBackup/Unity2018，保留包管理器中的 Unity IAP；补齐 Purchaser 新接口回调。
- 更新 ToLua 的 SkinWeights、Camera 视角转换和 InputField.EndEditEvent 绑定，以及绑定生成配置。
- 更新 LUT 纹理导入格式、Graphics.Blit 空参数类型、AssetBundle 打包选项。
- EasyTouch 欢迎窗口延迟到编辑器回调后初始化，避免构造期间调用 EditorPrefs。
- JButton 对不可读/Crunch 纹理保留矩形点击检测；避免 Unity 6 setter 对零阈值同样抛错。
- 对 BestHTTP 的 DontDestroyOnLoad 调用增加 Application.isPlaying 判断。原始 DLL 已备份。
- Logo 视频从旧 Handheld API 改为 VideoPlayer，修复 Player 独有编译错误。
- hotupdate 已设为 Build Settings 首场景。
- 添加场景 AudioListener 兜底，优先使用场景自己的监听器，消除战斗场景缺少声音监听的持续警告。
- 为 ReleaseEN/bg 创建独立本地数据库、Redis、Session 设置与 Docker Compose。
- 按 last_db_struct.txt 同步完整数据库结构；初始化游戏配置，通过原有发布接口同步商店配置。
- 修复 PHP 7.4 中旧 switch/continue、字符串下标、嵌套三元表达式、Redis delete 别名兼容问题。
- 没有发布 PVP 赛季时跳过每日赛季数据重置，避免登录访问空赛季配置。

## 文件与范围

- Windows 验证包：Builds/Unity6Validation/Kingsense.exe。
- 构建报告：MigrationBackup/unity6-build-report.json。
- 登录后运行验证：MigrationBackup/unity6-play-validation.log 与 unity6-console-validation.json。
- 截图：MigrationBackup/unity6-login.png、MigrationBackup/unity6-battle.png。
- 修改前文件：MigrationBackup/Unity2018 与 ../LocalServer/backup。
- 本地数据库最新结构/初始化数据：../LocalServer/init。

已验证的是 Unity Editor 本地开发流程与 Windows 编译。打包客户端仍保留原渠道网络配置，未验证其生产渠道登录或完整游戏内容；651 条旧插件/API 警告仍保留。
