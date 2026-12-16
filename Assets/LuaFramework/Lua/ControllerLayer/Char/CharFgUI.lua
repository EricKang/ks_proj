local CharFgUI = {}

CharFgUI.__index = CharFgUI

function CharFgUI:New(go, charController)
    local self = {}
    setmetatable(self, CharFgUI)

    self.gameObject = go
    self.transform = self.gameObject.transform
    self.charController = charController

    local tr = self.transform

    self.tr_fg = nil
    self.NowFg = 0

    self.closeBtn = self.transform:Find("up/CloseBtn"):GetComponent("JButton")
    self.closeBtn:SetOnClickLuaCallback(handler(self, self.OnCloseClick))

    local changeBtn = self.transform:Find("up/changeBtn").gameObject
    changeBtn:SetActive(false)

    -- self.easyTouch = self.transform:Find("Easytouch"):GetComponent("EasyTouch")

    -- self:setEasyTouch()
    self.gameObject:SetActive(true)

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.gameObject:SetActive(false)
    return self
end

function CharFgUI:onUpdate()
    -- luaIdePrintWarn("aaaas")
    if UnityEngine.Input.GetMouseButtonDown(0) then
        --记录鼠标按下的位置
        self.mouseDownPos = UnityEngine.Input.mousePosition
        self.mouseMoveX = self.LoopShowold.x - self.mouseDownPos.x
        self.mouseMoveY = self.LoopShowold.y - self.mouseDownPos.y
    end

    if UnityEngine.Input.GetMouseButton(0) then
        local p = self.tr_fg.localPosition
        p.x = UnityEngine.Input.mousePosition.x + self.mouseMoveX
        p.y = UnityEngine.Input.mousePosition.y + self.mouseMoveY
        self.tr_fg.localPosition = p
    end

    if UnityEngine.Input.GetMouseButtonUp(0) then
        self.LoopShowold = self.tr_fg.localPosition
    end
end

function CharFgUI:setEasyTouch()
    if true then --临时关闭
        return
    end
    
    if self.easyTouchSetted then
        return
    end

    print("init easy touch")
    self.easyTouchSetted = true

    -- self.easy_touchdown = Util.EasyTouchTouchDownCallback(handler(self, self.On_TouchDown))
    -- self.easyTouch.On_TouchDown = self.easyTouch.On_TouchDown + self.easy_touchdown
    -- self.easy_touchstart = Util.EasyTouchTouchStartCallback(handler(self, self.OnFingerDown))
    -- self.easyTouch.On_TouchStart = self.easyTouch.On_TouchStart + self.easy_touchstart
    -- self.easy_fingerup = Util.EasyTouchTouchUpCallback(handler(self, self.OnFingerUp))
    -- self.easyTouch.On_TouchUp = self.easyTouch.On_TouchUp + self.easy_fingerup
    self.easy_dragstart = Util.EasyTouchDragStartCallback(handler(self, self.On_DragStart))
    self.easyTouch.On_DragStart = self.easyTouch.On_DragStart + self.easy_dragstart
    self.easy_drag = Util.EasyTouchDragCallback(handler(self, self.On_Drag))
    self.easyTouch.On_Drag = self.easyTouch.On_Drag + self.easy_drag
    self.easy_dragend = Util.EasyTouchDragEndCallback(handler(self, self.On_DragEnd))
    self.easyTouch.On_DragEnd = self.easyTouch.On_DragEnd + self.easy_dragend
end

function CharFgUI:On_TouchDown(gesture)
    print("easytouch on touch down")
end

function CharFgUI:OnFingerDown(gesture)
    print("easytouch on finger down")
end

function CharFgUI:OnFingerUp(gesture)
    print("easytouch on finger up")
end

function CharFgUI:On_DragStart(gesture)
    print("on drag start")
    if gesture ~= nil then
        self.startPos = gesture.position
    end
end

function CharFgUI:On_Drag(gesture)
    print("on draging")
    if gesture ~= nil then
        local pos = gesture.position
        local difX = pos.x - self.startPos.x
        local difY = pos.y - self.startPos.y
        local p = self.tr_fg.localPosition
        p.x = p.x + difX
        p.y = p.y + difY
        self.startPos = pos
        self.tr_fg.localPosition = p
    end
end

function CharFgUI:On_DragEnd(gesture)
    print("on drag end")
    self.startPos = nil
end

function CharFgUI:Show(b)
    self.gameObject:SetActive(b)
    -- if b then
        -- self:setEasyTouch()
        -- self.easyTouch.SetEnabled(b)
    -- end

    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:OnCloseClick();
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function CharFgUI:ResetPos()
    --重置角色
    self.tr_fg.localPosition = Vector3(-116, 252, 0)
    self.tr_fg.localEulerAngles = Vector3(0, 0, 90)
    self.tr_fg.localScale = Vector3(1, 1, 1)
end

function CharFgUI:LoadHeroFg(sid)
    --var heroJo = AssetMgr.UnitDic[(int)sid];
    if self.NowFg == self.sid then
        self:ResetPos()
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    --加载spine
    local fgName = sid
    if GBIns:getHeroById(sid).skin > 0 then
        fgName = fgName .. "_" .. GBIns:getHeroById(sid).skin
    end

    --加载spine
    local gotemp = LG.AssetMgr.LoadHomeFg(fgName)
    local go = newObject(gotemp)

    go.transform:SetParent(self.transform)
    go.transform.localPosition = Vector3(1000, 710, 0)
    go.transform:GetChild(0).transform.localEulerAngles = Vector3(0, 0, 90)

    --君梦皮肤特判
    if tonumber(sid) ==10018 and  GBIns:getHeroById(sid).skin==1019 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-481, -749, 0)
    end
    --与君皮肤特判
    if tonumber(sid) ==10007 and  GBIns:getHeroById(sid).skin==1003 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-672, -854, 0)
    end
    if tonumber(sid) ==10007 and  GBIns:getHeroById(sid).skin==0 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-479, -650, 0)
    end
    if tonumber(sid) ==10007 and  GBIns:getHeroById(sid).skin==1003 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-598, -727, 0)
    end
    if tonumber(sid) ==10017 and  GBIns:getHeroById(sid).skin==1034 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-489, -780, 0)
    end
    if tonumber(sid) ==10026 and  GBIns:getHeroById(sid).skin==0 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-517, -793, 0)
    end
    --偶像肤特判
    if tonumber(sid) ==10031 and  GBIns:getHeroById(sid).skin==1029 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-549, -754, 0)
    end

    if tonumber(sid) == 10029 and  GBIns:getHeroById(sid).skin==0 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-389, -689, 0)
    end
    if tonumber(sid) == 10015 and  GBIns:getHeroById(sid).skin==1024 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-487, -737, 0)
    end
    if tonumber(sid) == 10054 and  GBIns:getHeroById(sid).skin==0 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-395, -696, 0)
    end
    if tonumber(sid) == 10021 and  GBIns:getHeroById(sid).skin==0 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-475, -699, 0)
    end

    if tonumber(sid) == 10045 and  GBIns:getHeroById(sid).skin==0 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-397, -731, 0)
    end

    if tonumber(sid) == 10001 and  GBIns:getHeroById(sid).skin==1001 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-195, -710, 0)
    end

    if tonumber(sid) == 10022 and  GBIns:getHeroById(sid).skin==1008 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-397, -731, 0)
    end

    if tonumber(sid) == 10034 and  GBIns:getHeroById(sid).skin==1021 then
        go.transform:GetChild(0).transform.localPosition = Vector3(-367, -748, 0)
    end

    go.transform.localScale = Vector3(1, 1, 1)
    self.tr_fg = go.transform
    self.LoopShowold = self.tr_fg.localPosition

    -- go:AddComponent(typeof(MyPinch))
end

function CharFgUI:UnLoadHeroFg()
    self.NowFg = 0
    if self.tr_fg ~= nil then
        destroy(self.tr_fg.gameObject)
    end
    self.tr_fg = nil
end

function CharFgUI:OnCloseClick()
    self:Show(false)
    self.charController:IsView(true)
end

function CharFgUI:onDestroy()
    -- self:undoEasyTouch()
end

function CharFgUI:undoEasyTouch()
    -- self.easyTouch.On_TouchDown = self.easyTouch.On_TouchDown - self.easy_touchdown

    -- self.easyTouch.On_TouchStart = self.easyTouch.On_TouchStart - self.easy_touchstart

    -- self.easyTouch.On_TouchUp = self.easyTouch.On_TouchUp - self.easy_fingerup
    self.easyTouch.On_DragStart = self.easyTouch.On_DragStart - self.easy_dragstart
    self.easyTouch.On_Drag = self.easyTouch.On_Drag - self.easy_drag
    self.easyTouch.On_DragEnd = self.easyTouch.On_DragEnd - self.easy_dragend
end

return CharFgUI
