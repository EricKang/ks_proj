local AsyncUI = require("Utils.AsyncUI")
local NewGuideControllerLayer = {}

NewGuideControllerLayer.__index = NewGuideControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local GuideControllerLayer = import("ControllerLayer.GuideControllerLayer")

function NewGuideControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, NewGuideControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = NewGuideControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.NewBase.NewGuideControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function NewGuideControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Guide/GuideDressItem",
        "UI/Guide/GuideFetterItem",
        "UI/Guide/GuideHeroItem",
        "UI/Guide/GuidePowerItem",
        "UI/Guide/NewGuideController"
    }, oncomplete)
end

function NewGuideControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)



    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Guide",
        "NewGuideController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
        end, true, false)
    )

    self.indexPage = self.transform:Find("indexPage")
    self.titleGo = self.transform:Find("title").gameObject

    self.contentPage =
        AsyncUI.new(GuideControllerLayer, self.transform:Find("contentPage"), AsyncUI.action(function()
            self.indexPage.gameObject:SetActive(true)
            self.titleGo:SetActive(true)
        end, true, false), handler(self, self.onBackHomeBtnClick), AsyncUI.action(function(b)
            self.gameObject:SetActive(b)
        end, true, false))

    self.contentPage.gameObject:SetActive(false)

    for i = 1, 5 do
        local btn = self.indexPage:Find("btn" .. i)
        btn:GetComponent("JButton"):SetOnClickLuaCallback(
            AsyncUI.action(function()
                self.indexPage.gameObject:SetActive(false)
                self.titleGo:SetActive(false)
                self.contentPage:Show(true)
                self.contentPage:MakeSelect(i)
            end, true, false)
        )
    end

    self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )

    self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackHomeBtnClick()
        end, true, false)
    )

    --系统规则
    self.transform:Find("title/RuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )

    self:Show(true)

    return self

end

function NewGuideControllerLayer:Show(b)
    self.gameObject:SetActive(b)

    if b then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onBackBtnClick()
            end, true, false)
        )
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function NewGuideControllerLayer:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

function NewGuideControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false)
    destroy(self.gameObject)
    self:onAllfinish()
end

--显示系统规则
function NewGuideControllerLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg2({"data"}, nil)
end


AsyncUI.install(NewGuideControllerLayer, "ControllerLayer.NewBase.NewGuideControllerLayer", 4, true)
return NewGuideControllerLayer
