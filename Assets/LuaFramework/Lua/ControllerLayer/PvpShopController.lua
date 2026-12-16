local PvpShopController = {
}

PvpShopController.__index = PvpShopController;
local ItemDic = require "Config.ItemDic"
local PvpPraticeShopItem= import(".PraticePvp.PvpPraticeShopItem")
local LuaResManager = require("Utils.LuaResManager")
function PvpShopController:New(parentTransform, onfinished, onAllfinish, beforeInit)
    local self = {}; 
    setmetatable(self, PvpShopController); 
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.parentTransform = parentTransform
    self.beforeInit = beforeInit

    GBIns:getAsyPvpShopInfo(
        function()
            
            self:Init();
        
        end,
        function()
            logError("拉取商店列表失败")
            self.onfinished();
        end
    )

    return self; 
end

function PvpShopController:Init()
    if self.beforeInit ~= nil then
        self.beforeInit()
    end

    LuaResManager:loadRes(
        "Pvp",
        "PvpShopController",
        function(_prefab)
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
        end
    )

    self.btn3 = self.transform:Find("backBtn"):GetComponent("JButton");
    self.btn3:SetOnClickLuaCallback(function (_jb)
        self:onBackBtnClick();
    end);

    --代币
    self.DaibiIcon = self.transform:Find("Items/icon"):GetComponent("Image")
    self.DaibiNum = self.transform:Find("Items/num"):GetComponent("Text")


    --shopitem
    self.SCView = self.transform:Find("Scroll View"):GetComponent("SuperScrollViewController")
    self.go_shopItem = self.transform:Find("PvpShopItem").gameObject
    self.go_shopItem:SetActive(false);
    self.shopItems={};

    self:Show(true);
end

function PvpShopController:OnRefeshShopItem(_transform, ID)
    local info = self.shopItems[ID]
    local it = PvpPraticeShopItem:New(_transform,function ( info )
        self:BuyItem(info);
    end);
    it:SetItem(info);
end

function PvpShopController:BuyItem(info)

    local cost=info.cost;
    local name=ItemDic.instance():getItemCfgWithId(211).name;
    ShopBox:ShowContent(info, 3, function()
        if not GBIns:isItemEnough(211, cost) then
            return
        end

        GBIns:asyPvpShopBuy(info.id,
        function()
            
            self:RefeshItems();
        
        end,
        function()
            logError("购买失败")
        end
        )
    end)
    do return end


    local goodsName = ItemDic.instance():getItemCfgWithId(info.itemid).name
    PopTalkBox:ShowContentWithIdAndItemifno4(
        10037,
        cost.." ",
        name.." ",
        " "..info.count.." ",
        goodsName.." ",
        function()
            if not GBIns:isItemEnough(211, cost) then
                return
            end

            GBIns:asyPvpShopBuy(info.id,
            function()
                
                self:RefeshItems();
            
            end,
            function()
                logError("购买失败")
            end
            )
        end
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

    self.SCView:NewScroll(self.go_shopItem, #self.shopItems, function(Tr_item, _ItemId)
        self:OnRefeshShopItem(Tr_item, _ItemId + 1)
    end)
end



function PvpShopController:Show(b)
    self.gameObject:SetActive(b);
    if b then
        --代币



        self:RefeshItems();

    end


    if b then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:onBackBtnClick()
        end);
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

return PvpShopController