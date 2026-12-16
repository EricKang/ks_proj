# UI Addressables 异步加载规范

适用范围：hotupdate 使用的 ControllerLayer 界面、公共窗口和场景中的 UI。454 个 ControllerLayer 模块见 [全量清单](UI-Async-Inventory.md)，独立加载资源的构造入口有 132 个。仅绑定父页面已有对象的列表项保留原构造方式，资源由父页面预加载。

## 页面写法

```lua
local AsyncUI = require("Utils.AsyncUI")

function Example:New(parent, onfinished, onAllfinish, onloadcomplete)
    local self = setmetatable({}, Example)
    self._uiClass = Example
    self.parent = parent
    return AsyncUI.begin(self, "ControllerLayer.Example",
        AsyncUI.pack(parent, onfinished, onAllfinish), onloadcomplete)
end

function Example:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Example/Example",
        "UI/Example/ExampleItem"
    }, oncomplete)
end

function Example:afterpreload(parent, onfinished, onAllfinish)
    -- 原构造、实例化、控件绑定和初始化放在这里。
    -- LuaResManager:loadRes 从本页已预加载的资源作用域取 prefab。
end

AsyncUI.install(Example, "ControllerLayer.Example", 4, true)
return Example
```

install 的第四个参数表示 New 使用冒号定义；第三个参数是 onloadcomplete 的位置。业务参数、onfinished/onAllfinish 的含义保持原样。

## 调用与后续业务

直接调用 New 会立即返回原实例；控件需要等待成功回调：

```lua
self.example = Example:New(parent, onBack, onHome, function(view)
    self:Show(false)
    view:Refresh()
end)
```

迁移后的旧调用方也使用 AsyncUI.new：它在受管理的 Lua 协程中，内部注入 onloadcomplete，并从完成回调恢复后续代码。

```lua
AsyncUI.run(function()
    self.example = AsyncUI.new(Example, parent, onBack, onHome)
    self:Show(false)
    self.example:Refresh()
end)
```

有条件分支的跳转可用 AsyncUI.deferHide 登记来源页隐藏操作，由下一次成功加载触发；加载失败或取消不会提前隐藏来源页。不要在异步初始化前直接读取新页面的 transform 或子控件。

## 生命周期

- preload 开始计入 loading，完成、失败和取消均配平。初始化中的父对象销毁或换场景会取消。
- 完成回调在预制体和控件绑定就绪后执行一次。先请求数据后创建界面的页面，也等待实际界面与初始化回调结束。
- 初始化期间外部调用的方法等待就绪；等待方法不计入初始化任务，避免互相等待。
- 返回键注册在调用方的隐藏和后续操作结束后生效。
- 每个界面持有独立资源作用域。父子界面和共享缓存资源会各自获取引用；界面销毁后释放。
- 仅已预加载的资源可直接取用。需要的额外资源通过 Addressables 异步加载；缓存命中也须持有自己的引用。
- UI 延时操作使用 AsyncUI.step/wait，并检查返回值；界面销毁后终止后续操作。原 ToLua 协程句柄保持有效，coroutine.stop 可继续使用。
- Spine、Sprite、Effect 继续使用各自的异步接口，不改回直接同步读取。

## 资源配置

编辑器执行 Tools / Addressables / Configure All UI，或通过 CLI 调用 UIAddressablesSetup.Configure()。声明位于 Assets/LuaFramework/Editor/UIResourceRequests.json，生成别名表 AsyncUICatalog.json。配置复用已有 Spine/Sprite/Effect/Upgrade 地址，不移动其条目。

UI_Async 使用本地 Addressables 路径、LZ4 和单独打包。实际构建需要 Build Player Content。编辑器的 Asset Database 测试不能代替真实 Bundle 测试。

## 验证边界

加载器、全部资源地址、全部页面预加载和页面交互分别记录。预加载通过不代表所有活动、平台账号、战斗和后台数据组合的交互均已实测。WASM Lua 运行库及 WebGL 构建不属于本轮 UI 加载迁移的验收结论。

[修改与测试计划](UI-Async-Plan.md) · [测试矩阵](UI-Async-Test-Matrix.md)
