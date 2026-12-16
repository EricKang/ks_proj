local AsyncUI = require("Utils.AsyncUI")
local PvpShopController = {
}

PvpShopController.__index = PvpShopController;
local ItemDic = require "Config.ItemDic"
local PvpPraticeShopItem= import(".PraticePvp.PvpPraticeShopItem")
local LuaResManager = require("Utils.LuaResManager")
function PvpShopController:New(parentTransform, onfinished, onAllfinish, beforeInit, onloadcomplete)
    local self = {}
    setmetatable(self, PvpShopController)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.beforeInit = beforeInit
    self._uiClass = PvpShopController
    return AsyncUI.begin(self, "ControllerLayer.PvpShopController", AsyncUI.pack(parentTransform, onfinished, onAllfinish, beforeInit), onloadcomplete)
end

function PvpShopController:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Pvp/PvpShopController"
    }, oncomplete)
end

function PvpShopController:afterpreload(parentTransform, onfinished, onAllfinish, beforeInit)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    self.beforeInit = beforeInit

    GBIns:getAsyPvpShopInfo(
        AsyncUI.action(function()
            
            self:Init();
        
        end, true, false),
        AsyncUI.action(function()
            logError("拉取商店列表失败")
            self.onfinished();
        end, true, false)
    )

    return self

end

function PvpShopController:Init()
    return AsyncUI.run(function()
    if self.beforeInit ~= nil then
        self.beforeInit()
    end

    LuaResManager:loadRes(
        "Pvp",
        "PvpShopController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            copyBlackBorder(self.transform);
            _go.transform:SetParent(self.parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one

            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

    self.btn3 = self.transform:Find("backBtn"):GetComponent("JButton");
    self.btn3:SetOnClickLuaCallback(AsyncUI.action(function (_jb)
        self:onBackBtnClick();
    end, true, false));

    --代币
    self.DaibiIcon = self.transform:Find("Items/icon"):GetComponent("Image")
    self.DaibiNum = self.transform:Find("Items/num"):GetComponent("Text")


    --shopitem
    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_shopItem = self.transform:Find("PvpShopItem").gameObject
    self.go_shopItem:SetActive(false);
    self.shopItems={};

    self:Show(true);

    end)
end

function PvpShopController:OnRefeshShopItem(_transform, ID)
    local info = self.shopItems[ID]
    local it = PvpPraticeShopItem:New(_transform,AsyncUI.action(function ( info )
        self:BuyItem(info);
    end, true, false));
    it:SetItem(info);
end

function PvpShopController:BuyItem(info)

    local cost=info.cost;
    local name=ItemDic.instance():getItemCfgWithId(211).name;
    ShopBox:ShowContent(info, 3, AsyncUI.action(function()
        if not GBIns:isItemEnough(211, cost) then
            return
        end

        GBIns:asyPvpShopBuy(info.id,
        AsyncUI.action(function()
            
            self:RefeshItems();
        
        end, true, false),
        AsyncUI.action(function()
            logError("购买失败")
        end, true, false)
        )
    end, true, false))
    do return end


    local goodsName = ItemDic.instance():getItemCfgWithId(info.itemid).name
    PopTalkBox:ShowContentWithIdAndItemifno4(
        10037,
        cost.." ",
        name.." ",
        " "..info.count.." ",
        goodsName.." ",
        AsyncUI.action(function()
            if not GBIns:isItemEnough(211, cost) then
                return
            end

            GBIns:asyPvpShopBuy(info.id,
            AsyncUI.action(function()
                
                self:RefeshItems();
            
            end, true, false),
            AsyncUI.action(function()
                logError("购买失败")
            end, true, false)
            )
        end, true, false)
    )


end

function PvpShopController:RefeshItems()

    local itjo = ItemDic.instance():getItemCfgWithId(211);
    self.DaibiIcon.sprite= DD.SkillAtlas[itjo.icon];
    local num2=0;
    local it=GBIns.items["211"];
    if it~=nil then
        num2=it;
    end
    self.DaibiNum.text=num2;

    local items=GBIns.ansyPvpShop.list;
    table.Clear(self.shopItems);
    if items~=nil then
        for i=1,#items do
            
            table.insert( self.shopItems, items[i] )

        end
    end

    self.SCView:NewScroll(self.go_shopItem, #self.shopItems, AsyncUI.action(function(Tr_item, _ItemId)
        self:OnRefeshShopItem(Tr_item, _ItemId + 1)
    end, true, false))
end



function PvpShopController:Show(b)
    self.gameObject:SetActive(b);
    if b then
        --代币



        self:RefeshItems();

    end


    if b then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onBackBtnClick()
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function PvpShopController:onBackBtnClick()
    self:Show(false)
    destroy(self.gameObject)
    self:onfinished()
end

--刷新标题栏
function PvpShopController:RefeshTitle()
    -- self.title:refreshTitle()
end
function PvpShopController:onDestroy()

end


AsyncUI.install(PvpShopController, "ControllerLayer.PvpShopController", 5, true)
return PvpShopController