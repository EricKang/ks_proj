local AsyncUI = require("Utils.AsyncUI")
local TowerControllerLayer = {}

TowerControllerLayer.__index = TowerControllerLayer
local LuaResManager = require("Utils.LuaResManager")
local TowerDetailPanel = import(".Tower.TowerDetailPanel")
local TowerTeamChangePanel = import(".Tower.TowerTeamChangePanel")
local ActiveConfig = import("Config.ActiveConfig")
--local NewShopControllerLayer = import("ControllerLayer.NewShopControllerLayer")
local ShopControllerLayer = import("ControllerLayer.ShopControllerLayer")

function TowerControllerLayer:New(parent, onfinished, onAllfinish, onLoadFinish, onloadcomplete)
    local self = {}
    setmetatable(self, TowerControllerLayer)
    self.parent = parent
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.onLoadFinish = onLoadFinish
    self._uiClass = TowerControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.TowerControllerLayer", AsyncUI.pack(parent, onfinished, onAllfinish, onLoadFinish), onloadcomplete)
end

function TowerControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Tower/TowerController"
    }, oncomplete)
end

function TowerControllerLayer:afterpreload(parent, onfinished, onAllfinish, onLoadFinish)



    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Tower",
        "TowerController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parent)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            -- copyBlackBorder(self.transform);
            if type(onLoadFinish) == "function" then
                onLoadFinish()
            end
        end, true, false)
    )

    local tr = self.transform

    self.ETCPanel = TowerTeamChangePanel:New(tr:Find("EventTeamChangePanel"), self)
    self.EDPanel = TowerDetailPanel:New(tr:Find("EventDetialPanel"), handler(self, self.onBackHomeClick), self)

    self.btn_info = self.transform:Find("EventDetialPanel/title/RuleBtn2")
    self.btn_info:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function(_jb)
            self:OnRuleClick()
        end, true, false)
    )

    self:Show(false)

    self:decoratorFunc()
    return self

end

function TowerControllerLayer:OnRuleClick()

    TutoInfoBox:ShowMultiTutoImg2({"save1", "save2", "save3", "save4"}, nil)
end

function TowerControllerLayer:Show(b)
    self.gameObject:SetActive(b)

end

function TowerControllerLayer:HideAll()
    self.ETCPanel:Show(false)
    self.EDPanel:Show(false)
end

function TowerControllerLayer:ShowBase()
    self:HideAll()
end

function TowerControllerLayer:ShowTeamChange()
    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self.ETCPanel:onBackClick();
    end, true, false));
    self.ETCPanel:Show(true)
end

function TowerControllerLayer:ShowGift(isFromBase, requestEnd)
    return AsyncUI.run(function()

    --判断爬塔商店是否开启
    local twCfg=ActiveConfig.tower;--爬塔配置
    local isOpen=false;
    for i=1,#twCfg.shopsCfg do
        local cfg=twCfg.shopsCfg[i];
        local ds=GBIns:getServerDateStamp();
        if ds<tonumber(cfg.end_time) and ds>tonumber(cfg.start_time) then
            isOpen=true;
        end
    end

    if not isOpen then
        --商店暂未开放
        PopBox:ShowPopID(20066);
        do return end
    end

    --NewShopControllerLayer:New(getRootPos(), function()
    AsyncUI.new(ShopControllerLayer, getRootPos(), AsyncUI.action(function()
        if not isFromBase then
            self:Show(true)
        else

        end
    end, true, false), handler(self, self.onBackHomeClick), AsyncUI.action(function()
        self:Show(false)
        if isFromBase then

        end
    end, true, false), 17)



    end)
end

function TowerControllerLayer:ShowDetail()
    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self.EDPanel:OnBackClick();
    end, true, false));
    self:HideAll()
    self:Show(true)
    self.EDPanel:Show(true)
end


function TowerControllerLayer:onBackClick()
    destroy(self.gameObject)
    self.onfinished()
end

function TowerControllerLayer:onBackHomeClick()
    destroy(self.gameObject)
    self.onAllfinish()
end

function TowerControllerLayer:decoratorFunc( )
    self.baseCheck = AsyncUI.action(function(func)
        ActiveConfig.lvCheck(AsyncUI.action(function()
            ActiveConfig.lvCheck(func)
        end, true, false))
    end, true, false)
end

function TowerControllerLayer.onBackCheck(func)
    -- print("CHECK TOWER BACK")

    if type(func) == "function" then
        func()
    end
end




AsyncUI.install(TowerControllerLayer, "ControllerLayer.TowerControllerLayer", 5, true)
return TowerControllerLayer
