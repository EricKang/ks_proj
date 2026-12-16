local DropShopPopBox = {
}

DropShopPopBox.__index = DropShopPopBox;
local DropShopBuyItem = import (".DropShopBuyItem");
local ItemDic = require "Config.ItemDic"

function DropShopPopBox:New(Transform,onconfirmClick) 
    local self = {}; 
    setmetatable(self, DropShopPopBox); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;


    self.name=self.transform:Find("content/name"):GetComponent("Text");
    self.icon=self.transform:Find("content/Icon"):GetComponent("Image");
    self.num=self.transform:Find("content/num"):GetComponent("Text");
    self.numGet=self.transform:Find("content/numget"):GetComponent("Text");

    self.title=self.transform:Find("sell/num2"):GetComponent("Text");
    self.usenum=self.transform:Find("sell/num1"):GetComponent("Text");
    self.numMin=self.transform:Find("sell/min"):GetComponent("Text");
    self.numMax=self.transform:Find("sell/max"):GetComponent("Text");

    self.slider = self.transform:Find("sell/Slider"):GetComponent("Slider")

    local btnAdd=self.transform:Find("sell/add"):GetComponent("JButton")
    btnAdd:SetOnClickLuaCallback(
        function()
            self:OnAddBtnClick()
        end
    )

    local btnDel=self.transform:Find("sell/del"):GetComponent("JButton")
    btnDel:SetOnClickLuaCallback(
        function()
            self:OnDelBtnClick()
        end
    )

    self.back = self.transform:Find("bot/cancelBtn"):GetComponent("JButton")
    self.back:SetOnClickLuaCallback(
        function()
            self:Show(false);
        end
    )

    self.confirm = self.transform:Find("bot/confirmBtn"):GetComponent("JButton")
    self.confirm:SetOnClickLuaCallback(
        function()
            self:Show(false);
            onconfirmClick(self.id,self.buyNum);
        end
    )

    local white =self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:Show(false);
        end
    )



    self.itemUse={};
    self.item_go=self.transform:Find("content/items/item").gameObject;
    self.item_go:SetActive(false);



    self.gameObject:SetActive(false);

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self
end


function DropShopPopBox:refreshItemUse(items)
    for i=1,#self.itemUse do
        destroy(self.itemUse[i].gameObject);
        self.itemUse[i]=nil;
    end
    self.itemUse={};

    for k,v in pairs(items) do
        local go=newObject(self.item_go);
        go.transform:SetParent(self.item_go.transform.parent);
        go.transform.localScale=Vector3(1,1,1)
        go:SetActive(true);
        local dsci=DropShopBuyItem:New(go.transform);
        local it={};
        it.id=tonumber(k);
        it.num=tonumber(v);
        dsci:SetItem(it);
        table.insert( self.itemUse,dsci );
    end
end

function DropShopPopBox:RefeshInfo()
    self:refreshItemUse(self.cost2);
end

function DropShopPopBox:OnAddBtnClick()
    if self.buyNum<self.maxBuyNum then
        self.buyNum=self.buyNum+1
        self.slider.value=self.buyNum
    end
end

function DropShopPopBox:OnDelBtnClick()
    if self.buyNum>1 then
        self.buyNum=self.buyNum-1
        self.slider.value=self.buyNum
    end
end

function DropShopPopBox:onUpdate()
    self.buyNum=self.slider.value;
    self:UpdateItemNum()
end

function DropShopPopBox:UpdateItemNum()
    local useNum=self.buyNum;

    --刷新数量
    for i=1,#self.itemUse do
        self.itemUse[i]:UpdateItem(useNum);
    end

    self.title.text=  string.format(GetUITransTex(10901),useNum,self.maxBuyNum)  ;
    self.usenum.text=string.format(GetUITransTex(10902),useNum)  ;
    
    self.numGet.text=self.perGetNum*useNum;

end


function DropShopPopBox:Show(b,sitem)

    self.gameObject:SetActive(b);

    if b then
        self.id=sitem.Data.id
        self.cost2=sitem.Data.cost2;
        self.reward2=sitem.Data.reward2;


        self.maxBuyNum=sitem.maxBuyNum;
        self.buyNum=self.maxBuyNum--选择的数量
        self.slider.maxValue = sitem.maxBuyNum
        self.slider.minValue = 1

        self.slider.value = self.buyNum

        --当前持有的数量
        for k,v in pairs(self.reward2) do
            self.perGetNum=tonumber(v);--单次获得的数量
            local id=tonumber(k)
            local itemCount = GBIns:getItemCountById(id)
            self.num.text = GetUITransTex(10024) .. " " .. itemCount

            local it=ItemDic.instance():getItemCfgWithId(id)
            self.icon.sprite=DD.SkillAtlas:get_Item(it.icon)
            self.name.text=it.name;
        end
       

        self.numMin.text = 1
        self.numMax.text = sitem.maxBuyNum

        self:RefeshInfo();

        self:UpdateItemNum();
    end


end


return DropShopPopBox