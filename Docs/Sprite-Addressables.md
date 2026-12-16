# Sprite Addressables 异步加载

统一入口接收使用图片的 Image 或 SpriteRenderer：

```lua
loadSprite(self.img, "dress_" .. dressId, dressId, "Dress", function(image, sprite)
    image:SetNativeSize()
    -- 在这里放置依赖真实图片的尺寸、布局等业务。
end, function(image, message)
    -- 可选：处理缺图；未提供时会记录错误，图片保持透明。
end)
```

调用立即设置 1×1 透明 Sprite，不修改 Image 颜色、RectTransform 或材质。真实图片通过 Addressables 异步加载后赋给原组件；完成回调收到原使用对象和真实 Sprite。即使命中缓存，完成回调也在调用返回后执行。

同一个组件的新请求取消旧请求，旧回调不再执行。对象销毁、加载中销毁，以及从未激活过的隐藏对象销毁，都会释放请求、回调和资源句柄。Image.overrideSprite 会清理，避免旧覆盖图挡住新图片。加载过程中同步赋入其他 Sprite 会取消旧结果的应用。

可选活动叠图使用 loadEventSprite(target, name, callback, onerror)，缺少图片时默认保持透明。LuaResManager:LoadAbSprite 改为接收 target 和 name，转调相同入口，不再同步返回 Sprite。

教程多页图片先记录图片名称，再对每个页面 Image 分别异步加载；通过目录过滤不存在的图片，保留页数和顺序。剧情人物的尺寸和显示设置位于回调中，并用请求版本防止旧回调重新显示已切换的人物。

剧情过渡需要顺序执行时使用 runSpriteSequence(function() ... awaitSprite(...) ... end)。awaitSprite 内部在完成回调中恢复独立 Lua 协程，后面的原有布局、渐变、业务回调在真实图片完成后执行。copySprite(target, source) 会保留来源图片的 Addressables 引用，适用于旧图和新图交叉渐变；直接复制 .sprite 不会保留加载句柄。

Tools > Addressables > Configure Async Sprites 扫描 AB_Datas 下 TextureImporter 类型为 Sprite 的图片，配置 Sprites_Async 分组和轻量资源目录。支持 png/jpg 等文件、单图与命名子 Sprite、原资源包别名，以及 HeroList/StoryHero/Dress 的 Hexie 路径。

验证：Unity 6 编译成功；928 个运行时 Lua 文件语法通过；24 项运行检查通过，覆盖六类图片、透明占位、异步赋图、保留尺寸和颜色、连续切图、隐藏对象、SpriteRenderer、销毁与取消后句柄归零。Lua 实测完成回调与 SetNativeSize、旧回调取消、协程顺序等待、复制保留图片引用、可选缺图回调通过。

本轮运行验证使用 Addressables Asset Database Play Mode；没有验证全部图片的打包资源或 WebGL 构建。StreamingAssets 和构建产物不提交。
