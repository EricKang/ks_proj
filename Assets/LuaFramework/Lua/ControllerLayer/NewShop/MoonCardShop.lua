local AsyncUI = require("Utils.AsyncUI")
local MoonCardShop = {}

MoonCardShop.__index = MoonCardShop

local LuaResManager = require("Utils.LuaResManager");
local MoonCardItem = import (".MoonCardItem");
local PurchaseConfig = import("Config.PurchaseConfig")
local PrivilegeConfig = require "Config.PrivilegeConfig"
local EventDispatcher = require("Common.EventDispatcher")


function MoonCardShop:New(transform, onloadcomplete)
    local self = {}
    setmetatable(self, MoonCardShop)
    self.transform = transform
    self._uiClass = MoonCardShop
    return AsyncUI.begin(self, "ControllerLayer.NewShop.MoonCardShop", AsyncUI.pack(transform), onloadcomplete)
end

function MoonCardShop:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cash/MoonCardItem"
    }, oncomplete)
end

function MoonCardShop:afterpreload(transform)



    self.gameObject = transform.gameObject
    self.transform = transform

    --黑市补给（月卡）
    self.MoonCardItems = {}
    self.tr_MoonCardRoot = Util.FindChild(self.transform, "MoonCardList")

    local tr = Util.FindChild(self.transform, "MoonCardItem")
    if tr then
        self.MoonCard_Item = tr.gameObject
    else
        LuaResManager:loadRes(
            "Cash",
            "MoonCardItem",
            AsyncUI.action(function(_prefab)
                self.MoonCard_Item = newObject(_prefab)
            end, true, false)
        )
    end
    self.gameObject:SetActive(true)
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    if not GBIns:hadBought(6041) and GBIns:GetServerTime() < (GBIns.reg_time + 3 * 24 * 60 * 60) then
        ld:SetOnUpdateDelegate(handler(self, self.onUpdate))
    end

    self.MoonCard_Item:SetActive(false)

    self.MonnCardInfoBox = Util.FindChild(self.transform, "MonnCardInfoBox").gameObject
    self.ExMoonCardTitle = Util.FindChild(self.MonnCardInfoBox.transform, "ExMoonCardTitle"):GetComponent("Text")
    self.ExCards = {}
    self.ExPartitle = {}
    self.ExParinfo = {}
    local Tr_ExCard = Util.FindChild(self.MonnCardInfoBox.transform, "ExCardInfos")
    for i = 0, Tr_ExCard.childCount - 1 do
        local cardinfo = Tr_ExCard:GetChild(i).gameObject
        local info1 = Util.FindChild(Tr_ExCard:GetChild(i), "info1"):GetComponent("Text")
        local info2 = Util.FindChild(Tr_ExCard:GetChild(i), "info2"):GetComponent("Text")
        table.insert(self.ExCards, cardinfo)
        table.insert(self.ExPartitle, info1)
        table.insert(self.ExParinfo, info2)
    end
    local CloseExCard =
        Util.FindChild(self.MonnCardInfoBox.transform, "Close"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:CloseExInfo()
        end, true, false)
    )

    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.refreshShop))
    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    self.isShow=false;
    self.SCView_MoonCard = self.tr_MoonCardRoot:GetComponent("SuperScrollViewController")


    return self

end


function MoonCardShop:onDestroy()
    EventDispatcher.instance():removeEvent("onPayRefeshUI", self.refresh_handler)
end

function MoonCardShop:refreshShop()
    if self.isShow and self.gameObject~=nil and self.gameObject.activeSelf then
        self:RefeshMoonCard()
    end
end


function MoonCardShop:Show(bool)
    self.isShow=bool;
    self.gameObject:SetActive(bool);
    if bool then
        self:RefeshMoonCard();
    else
        
    end
end

--刷新月卡
function MoonCardShop:RefeshMoonCard()
    self:GetMoonCardList();
    self.SCView_MoonCard:NewScroll(self.MoonCard_Item,#self.ShowList_MoonCard , AsyncUI.action(function (Tr_item , _ItemId)
        self:OnRefeshMoonCard(Tr_item, _ItemId + 1)
    end, true, false));
end

--刷新月卡(不删除原有月卡,切Tag的时候用)
function MoonCardShop:ContiRefeshMoonCard()
    self:GetMoonCardList();
    self.SCView_MoonCard:ContinueScroll(#self.ShowList_MoonCard);
end

--刷新单个月卡
function MoonCardShop:OnRefeshMoonCard(_transform, ID)
    if self.ShowList_MoonCard[ID].stock_id == 6001 or self.ShowList_MoonCard[ID].stock_id == 6041 then
        local mi = MoonCardItem:SetItem(_transform, self.ShowList_MoonCard[ID],AsyncUI.action(function (_mi)
            self:OnExMoonCardItemClick(_mi);
        end, true, false),AsyncUI.action(function (_mi)
            self:OnMoonCardBuy(_mi)
        end, true, false));
        table.insert(self.MoonCardItems, mi);
    else
        local mi = MoonCardItem:SetExItem(_transform, self.ShowList_MoonCard[ID],AsyncUI.action(function (_mi)
            self:OnExMoonCardItemClick(_mi);
        end, true, false),AsyncUI.action(function (_mi)
            self:OnExMoonCardBuy(_mi)
        end, true, false));
        table.insert(self.MoonCardItems, mi);
    end
end

function MoonCardShop:onUpdate( )
    if self.lastRefreshTime and self.lastRefreshTime < (GBIns.reg_time + 3 * 24 * 60 * 60) then
        if GBIns:GetServerTime() > (GBIns.reg_time + 3 * 24 * 60 * 60) then
            self:ContiRefeshMoonCard()
        end
    end
end

--从表里拿月卡
function MoonCardShop:GetMoonCardList()
    self.lastRefreshTime = GBIns:GetServerTime()

    self.ShowList_MoonCard = {};
    self.MoonCardItems = {};
    
    local ShopList = GBIns:getShop(6)

    for k,v in pairs(ShopList) do
        local cfg = PurchaseConfig.instance():getItemCfgWithId(v.stock_id)
        if cfg then
            if cfg.unlock_show ~= nil and cfg.unlock_show ~= 0 then
                local ucfg = PurchaseConfig.instance():getItemCfgWithId(cfg.unlock_show)
                if ucfg then
                    local expire = false
                    if ucfg.id == 6041 then
                        if GBIns.reg_time + 3 * 24 * 60 * 60 < GBIns:GetServerTime() then
                            expire = true
                        end
                    end
                    if expire or GBIns:hadBought(tonumber(cfg.unlock_show)) then
                        table.insert(self.ShowList_MoonCard,v);    
                    else
                        local had = false
                        for _k, _v in pairs(ShopList) do
                            if _v.stock_id == cfg.unlock_show then
                                had = true
                                break
                            end
                        end
                        if not had then
                            v.stock_id = cfg.unlock_show
                            table.insert(self.ShowList_MoonCard, v); 
                        end
                    end
                else
                    table.insert(self.ShowList_MoonCard,v);
                end
            elseif cfg.times == 1 then
                local expire = false
                if cfg.id == 6041 then
                    if GBIns.reg_time + 3 * 24 * 60 * 60 < GBIns:GetServerTime() then
                        expire = true
                    end
                end
                if not GBIns:hadBought(v.stock_id) and not expire then
                    table.insert(self.ShowList_MoonCard,v);
                end
            else
                table.insert(self.ShowList_MoonCard,v);
            end
        end
    end



    -- for i = #self.ShowList_MoonCard + 1 , 3 do
    --     table.insert(self.ShowList_MoonCard, {})
    -- end
end

--点击单个特权月卡
function MoonCardShop:OnExMoonCardItemClick(_mi)
    self.MonnCardInfoBox:SetActive(true)
    for k,v in pairs(self.ExCards) do
        v:SetActive(false)
    end

    local Index = 1
    local ExCard = _mi.MJO
    for k,v in pairs(ExCard.Pars) do
       local info = PrivilegeConfig.instance():getItemCfgWithId(v)
       self.ExCards[Index]:SetActive(true)
       self.ExPartitle[Index].text = info.name
       self.ExParinfo[Index].text = info.desc

       Index = Index + 1
    end
    self.ExMoonCardTitle.text = ExCard.name .. GetUITransTex(10236);
end
--点击单个特权月卡
function MoonCardShop:CloseExInfo()
    self.MonnCardInfoBox:SetActive(false)
end

--特权月卡购买
function MoonCardShop:OnExMoonCardBuy(_mi)
    if _mi.IsGet then
        if _mi.GetText.text == GetUITransTex(10653) then
            PopBox:ShowPopID(20164)
        end
    else
        GBIns:buyRMBItem(_mi.ItemID,AsyncUI.action(function (  )
            self:BuyFail()  
        end, true, false))
    end
end

--月卡购买/领取
function MoonCardShop:OnMoonCardBuy(_mi)
    if _mi.IsGet then
        --if _mi.GetText.text == GetUITransTex(10027) then--已领取
        if _mi.GetText.text == GetUITransTex(10653) then--已购买
            --PopBox:ShowPopID(20121)--已领取
            PopBox:ShowPopTex(GetUITransTex(10653))
        elseif _mi.GetText.text == GetUITransTex(10137) then
            GBIns:GetMoonCard(AsyncUI.action(function (  )
                self:ContiRefeshMoonCard()
            end, true, false),AsyncUI.action(function ( )
                
            end, true, false))
        end
    else
        GBIns:buyRMBItem(_mi.ItemID,AsyncUI.action(function (  )
            self:BuyFail()  
        end, true, false))
    end
end

--购买失败
function MoonCardShop:BuyFail()
    PopBox:ShowPopID(20120)
end


AsyncUI.install(MoonCardShop, "ControllerLayer.NewShop.MoonCardShop", 2, true)
return MoonCardShop
