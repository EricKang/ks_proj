local ComponentBase = import("Others.ComponentBase")

local PageView = {}

PageView.__index = PageView

function PageView:New(transform, onPageChangeFunc, loop, auto, autoTurnTime)
    local self = ComponentBase:New(transform, "PageView")
    local super_mt = getmetatable(self)
    -- 当方法在子类中查询不到时，再去父类中去查找。
    setmetatable(PageView, super_mt)
    -- 这样设置后，可以通过self.super.method(self, ...) 调用父类的已被覆盖的方法。
    self.super = setmetatable({}, super_mt)

    self.scrollRect = self.transform:GetComponent("ScrollRect")
    self.scrollRect.horizontalNormalizedPosition = 0

    self.loop = loop or false
    self.curIndex = 1
    self.totalNum = 0

    self.auto = auto or false
    self.autoTurnTick = 0
    self.autoTurnTime = autoTurnTime or 5
    self.autoTurnFrame = UnityEngine.Application.targetFrameRate * self.autoTurnTime

    self.onPageChangeFunc = onPageChangeFunc

    self.contentTr = self.scrollRect.transform:Find("Viewport/Content")
    self.adapt = self.contentTr:Find("adapt")   --用于全屏pageview屏幕适配调整，不需要时把宽度设为0即可

    self.pages = {}

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(function()
        self:onUpdate()
    end)

    setmetatable(self, PageView)

    return self
end

function PageView:init()
    self.scrollRect.horizontalNormalizedPosition = 0
    self.curIndex = 1
    self.autoTurnTick = 0
end

function PageView:addPage(item)
    self.totalNum = self.totalNum + 1
    item.transform:SetParent(self.contentTr)
    item.transform.localScale = Vector3.one
    item.transform.localPosition = Vector3.zero
    table.insert(self.pages, item)
end

function PageView:removePage(index)
    
end

function PageView:toPage(index)
    self.curIndex = index

    local max = self.totalNum - 1
    if max < 1 then
        max = 1
    end

    local destination = ((self.curIndex - 1) / max)
    local now = self.scrollRect.horizontalNormalizedPosition
    local duration = 0.3
    local durationFrame = duration * UnityEngine.Application.targetFrameRate
    coroutine.start(function()
        self.inTurning = true
        for i = 1, durationFrame - 1 do
            self.scrollRect.horizontalNormalizedPosition = now + (destination - now)/durationFrame * i
            coroutine.step(1)
        end
        self.scrollRect.horizontalNormalizedPosition = destination
        self.inTurning = false
    end)

    if self.onPageChangeFunc ~= nil then
        self.onPageChangeFunc(index)
    end

    self.autoTurnTick = 0
end

function PageView:toNextPage()
    local nextIndex = self.curIndex + 1
    if nextIndex > self.totalNum then
        if self.loop or self.auto then
            nextIndex = 1
        else
            self:toPage(self.curIndex)
            return
        end
    end
    self:toPage(nextIndex)
end

function PageView:toPrePage()
    local nextIndex = self.curIndex - 1
    if nextIndex < 1 then
        if self.loop or self.auto then
            nextIndex = self.totalNum
        else
            self:toPage(self.curIndex)
            return
        end
    end
    self:toPage(nextIndex)
end

function PageView:onUpdate()
    -- if UnityEngine.Input.GetMouseButtonUp(0) then
    --     self.isupdown = false
    --     self.FristIn = false
    -- end

    -- if self.isupdown then
    --     return
    -- end
    -- if self.FristIn then
    --     return
    -- end
    if self.inTurning then
        return
    end

    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.dragStartPos = UnityEngine.Input.mousePosition.x
        -- print("1" ..  UnityEngine.Input.mousePosition.x)
    end

    if UnityEngine.Input.GetMouseButtonUp(0) then
        local sensitive = UnityEngine.Screen.width * 0.1

        local distance = UnityEngine.Input.mousePosition.x - self.dragStartPos

        if distance > sensitive then
            self:toPrePage()
        elseif distance < -1 * sensitive then
            self:toNextPage()
        else
            self:toPage(self.curIndex)
        end
    end

    if self.auto then
        self.autoTurnTick = self.autoTurnTick + 1
        if self.autoTurnTick > self.autoTurnFrame then
            self.autoTurnTick = 0
            self:toNextPage()
        end
    end
end

function PageView:clearAll( )
    self.curIndex = 1
    self.totalNum = 0
    for k, v in pairs(self.pages) do
        destroy(v)
    end

    self.pages = {}
    self.scrollRect.horizontalNormalizedPosition = 0
end

function PageView:setAdpat(vec2)
    if self.adapt then
        self.adapt:GetComponent("RectTransform").sizeDelta = vec2
    end
end

return PageView
