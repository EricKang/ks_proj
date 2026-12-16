local NewGuideControllerLayer = {}

NewGuideControllerLayer.__index = NewGuideControllerLayer

local LuaResManager = require("Utils.LuaResManager")
local GuideControllerLayer = import("ControllerLayer.GuideControllerLayer")

function NewGuideControllerLayer:New(parentTransform, onfinished, onAllfinish)
    local self = {}
    setmetatable(self, NewGuideControllerLayer)

    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Guide",
        "NewGuideController",
        function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
        end
    )

    self.indexPage = self.transform:Find("indexPage")
    self.titleGo = self.transform:Find("title").gameObject

    self.contentPage =
        GuideControllerLayer:New(
        self.transform:Find("contentPage"),
        function()
            self.indexPage.gameObject:SetActive(true)
            self.titleGo:SetActive(true)
        end,
        handler(self, self.onBackHomeBtnClick),
        function(b)
            self.gameObject:SetActive(b)
        end
    )

    self.contentPage.gameObject:SetActive(false)

    for i = 1, 5 do
        local btn = self.indexPage:Find("btn" .. i)
        btn:GetComponent("JButton"):SetOnClickLuaCallback(
            function()
                self.indexPage.gameObject:SetActive(false)
                self.titleGo:SetActive(false)
                self.contentPage:Show(true)
                self.contentPage:MakeSelect(i)
            end
        )
    end

    self.transform:Find("title/backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBackBtnClick()
        end
    )

    self.transform:Find("title/backHome"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onBackHomeBtnClick()
        end
    )

    --系统规则
    self.transform:Find("title/RuleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onRuleBtnClick()
        end
    )

    self:Show(true)

    return self
end

function NewGuideControllerLayer:Show(b)
    self.gameObject:SetActive(b)

    if b then
        --返回键注册
        DD:AddBackBtn(
            function()
                self:onBackBtnClick()
            end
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

return NewGuideControllerLayer
