local TowerControllerLayer = {}

TowerControllerLayer.__index = TowerControllerLayer
local LuaResManager = require("Utils.LuaResManager")
local TowerDetailPanel = import(".Tower.TowerDetailPanel")
local TowerTeamChangePanel = import(".Tower.TowerTeamChangePanel")
local ActiveConfig = import("Config.ActiveConfig")
--local NewShopControllerLayer = import("ControllerLayer.NewShopControllerLayer")
local ShopControllerLayer = import("ControllerLayer.ShopControllerLayer")

function TowerControllerLayer:New(parent, onfinished, onAllfinish, onLoadFinish)
    local self = {}
    setmetatable(self, TowerControllerLayer)

    self.onfinished = onfinished
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Tower",
        "TowerController",
        function(_prefab)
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
        end
    )

    local tr = self.transform

    self.ETCPanel = TowerTeamChangePanel:New(tr:Find("EventTeamChangePanel"), self)
    self.EDPanel = TowerDetailPanel:New(tr:Find("EventDetialPanel"), handler(self, self.onBackHomeClick), self)

    self.btn_info = self.transform:Find("EventDetialPanel/title/RuleBtn2")
    self.btn_info:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnRuleClick()
        end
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
    DD:AddBackBtn(function (  )
        self.ETCPanel:onBackClick();
    end);
    self.ETCPanel:Show(true)
end

function TowerControllerLayer:ShowGift(isFromBase, requestEnd)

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
        do return; end
    end

    --NewShopControllerLayer:New(getRootPos(), function()
    ShopControllerLayer:New(getRootPos(), function()
        if not isFromBase then
            self:Show(true)
        else

        end
    end, handler(self, self.onBackHomeClick), function()
        self:Show(false)
        if isFromBase then

        end
    end, 17)


end

function TowerControllerLayer:ShowDetail()
    --返回键注册
    DD:AddBackBtn(function (  )
        self.EDPanel:OnBackClick();
    end);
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
    self.baseCheck = function(func)
        ActiveConfig.lvCheck(function()
            ActiveConfig.lvCheck(func)
        end)
    end
end

function TowerControllerLayer.onBackCheck(func)
    -- print("CHECK TOWER BACK")

    if type(func) == "function" then
        func()
    end
end



return TowerControllerLayer
