local SkillInfo = {
    delay = 0.1
}

SkillInfo.__index = SkillInfo
local BuffConfig = import("Config.BuffConfig")
local TileObjConfig = import "Config.TileObjConfig"
local CardBuff = import ".CardBuff"
local SkillRangeView = import ".SkillRangeView"
local SkillConfig = import "Config.SkillConfig"
local UnitConfig = import "Config.UnitConfig"
local GBLua = import("Entity.GBLua");
local SkillTr = import(".SkillTr")
local EventDispatcher = import("Common.EventDispatcher")

function SkillInfo:New(bs, transform,onClick)
    local self = {}
    setmetatable(self, SkillInfo)

    self.battleScene = bs
    self.tweenerList = {}

    self.onClick=onClick;

    self.transform = transform
    self.gameObject = transform.gameObject
    self.isUseCard = false

    self.anim = transform:GetComponent("Animator")
    self.go0 = transform:Find("bg0").gameObject
    self.go1 = transform:Find("bg1").gameObject

    local closeBtn = self.transform:Find("close"):GetComponent("JButton")
    if closeBtn then
        closeBtn:SetOnClickLuaCallback(handler(self, self.forceHide))
        self.closeGo = closeBtn.gameObject
    end

    self.go_shifang = transform:Find("kapai_shifang").gameObject
    self.go_shifang:SetActive(false)

    local skill1Tr = self.transform:Find("skill1")
    if skill1Tr then
        self.Skill1 = SkillTr:New(skill1Tr, bs)
    end
    local skill2Tr = self.transform:Find("skill2")
    if skill2Tr then
        self.Skill2 = SkillTr:New(skill2Tr, bs)
    end

    self.arrow = self.transform:Find("arrow") 

    self.listener = EventDispatcher.instance():addEvent("onSkillCardRemoved", function()
        self:hideSelf()
    end)

    self.gameObject:SetActive(true)

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    self.gameObject:SetActive(false)

    return self
end

function SkillInfo:SetCloseTutoEvt(_func)
    
    local closeBtn = self.transform:Find("close"):GetComponent("JButton")
    closeBtn:TutoEnable()
    closeBtn:ReplaceActionWithLuaFunc(_func, false) 
end

function SkillInfo:Show(pos, pms)
    if self.isUseCard then
        return
    end

    if self.Skill1 ~= nil then
        self.Skill1:Show(true, pms)
        self.Skill1.transform.localPosition = Vector3(0, -27, 0)
        self.Skill1.transform.localScale = Vector3(1, 1, 1)
    end

    if self.Skill2 ~= nil then
        self.Skill2:Show(false)
    end

    if self.arrow then
        self.arrow.gameObject:SetActive(false)
    end

    self:commonShow()
end

function SkillInfo:Show2(pms1, pms2)
    self.transform.localPosition = Vector3(-69, 19, 0)
    self.Skill1:Show(true, pms1)
    self.Skill2:Show(true, pms2)
    self.Skill1.transform.localPosition = Vector3(-315, -27, 0)
    self.Skill2.transform.localPosition = Vector3(355, -27, 0)

    if self.arrow then
        self.arrow.gameObject:SetActive(true)
    end

    self:commonShow()
end

function SkillInfo:commonShow( )
    self.go0:SetActive(true)
    self.go1:SetActive(true)
    if self.closeGo then
        self.closeGo:SetActive(true)
    end

    self.go_shifang:SetActive(false)

    self.transform.localPosition = Vector3(-69, 19, 0)

    for i, v in ipairs(self.tweenerList) do
        v:Kill()
    end
    table.Clear(self.tweenerList)
    self.isUseCard = false

    self.transform.localScale = Vector3(1, 1, 1)

    local tw = nil
    tw =
        self.transform:DOScale(1, 0):SetDelay(self.delay):OnComplete(
        funcToTweenAction(
            function()
                self.gameObject:SetActive(true)
                self.anim:SetInteger("state", 1)
            end
        )
    )

    table.insert(self.tweenerList, tw)
end

function SkillInfo:UserCard(pos, pms, func)
    self.isUseCard = true
    self:setOnHide(func)

    if self.closeGo then
        self.closeGo:SetActive(false)
    end

    self.go0:SetActive(false)
    self.go1:SetActive(false)

    self.gameObject:SetActive(true)
    self.go_shifang:SetActive(false)

    self.Skill1:Show(true, pms)

    -- set skin
    -- set headimg


    for i, v in ipairs(self.tweenerList) do
        v:Kill()
    end
    table.Clear(self.tweenerList)


    local tw = nil
    local transform = self.transform
    transform.localEulerAngles = Vector3(0, -90, -135)

    tw = transform:DORotate(Vector3(23, -75, -113), 0.133)
    table.insert(self.tweenerList, tw)

    tw = transform:DORotate(Vector3(40, -45, -67), 0.067):SetDelay(0.133)
    table.insert(self.tweenerList, tw)

    tw = transform:DORotate(Vector3(0, 0, 0), 0.133):SetDelay(0.2)
    table.insert(self.tweenerList, tw)

    transform.localPosition = pos
    tw = transform:DOLocalMove(Vector3(0, 63, 0), 0.333)
    table.insert(self.tweenerList, tw)

    transform.localScale = Vector3(1, 1, 1)
    tw = transform:DOScale(Vector3(1.1, 1.1, 1.1), 0.033):SetDelay(0.333)
    table.insert(self.tweenerList, tw)

    tw = transform:DOScale(Vector3(1, 1, 1), 0.1):SetDelay(0.367)
    table.insert(self.tweenerList, tw)

    tw =
        transform:DOScaleZ(1, 0):SetDelay(0.767):OnComplete(
        funcToTweenAction(
            function()
                self.go_shifang:SetActive(true)
            end
        )
    )
    table.insert(self.tweenerList, tw)

    tw =
        transform:DOScale(Vector3(1, 0, 1), 0.1):SetDelay(0.767):OnComplete(
        funcToTweenAction(
            function()
                self.isUseCard = false
                self:hideSelf()
                if self.closeGo then
                    self.closeGo:SetActive(true)
                end
            end
        )
    )
    table.insert(self.tweenerList, tw)
end

function SkillInfo:setOnHide(onhide)
    self.onhide = onhide
end

function SkillInfo:hideSelf()
    if self.isUseCard then
        return
    end

    for i, v in pairs(self.tweenerList) do
        v:Kill()
    end

    table.Clear(self.tweenerList)
    self.gameObject:SetActive(false)
    if self.onhide then
        self.onhide()
        self.onhide = nil
    end
end

function SkillInfo:forceHide()
    self.isUseCard = false
    self:hideSelf()

    if self.onClick~= nil then
        self.onClick();
    end

    --删除一个返回键
    if DD~= nil then
        DD:DelOneBackBtn()
    end
end

function SkillInfo:IsOpen()
    return self.gameObject.activeSelf
end

function SkillInfo:onDestroy()
    if self.listener then
        EventDispatcher.instance():removeEvent(self.listener.ename, self.listener.el)
    end
    self.listener = nil
end

return SkillInfo
