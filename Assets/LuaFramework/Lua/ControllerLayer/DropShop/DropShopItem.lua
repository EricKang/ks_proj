local DropShopItem = {
}

DropShopItem.__index = DropShopItem;
local DropShopCostItem = import (".DropShopCostItem");

function DropShopItem:New(Transform,data,onBuyClick) 
    local self = {}; 
    setmetatable(self, DropShopItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;


    self.idx_no=self.transform:Find("numbg/num"):GetComponent("Text");

    self.itemGet=DropShopCostItem:New(self.transform:Find("itemGet"));

    self.itemUse={};
    self.item_go=self.transform:Find("itemUse/item").gameObject;
    self.item_go:SetActive(false);

    self.go_buyBtn=self.transform:Find("btnbuy").gameObject;
    self.go_cantBtn=self.transform:Find("btncant").gameObject;
    self.go_nullBtn=self.transform:Find("btnnull").gameObject;


    self.limit1=self.transform:Find("limit1"):GetComponent("Text");
    self.limit2=self.transform:Find("limit2"):GetComponent("Text");

    self.go_buyBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()



            onBuyClick(self);
        end
    )

    self.go_cantBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            
        end
    )

    self:refreshMe(data)
    return self
end


function DropShopItem:refreshItemUse(items)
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
        
        local dsci=DropShopCostItem:New(go.transform);
        local it={};
        it.id=tonumber(k);
        it.num=tonumber(v);
        dsci:SetItem(it);
        dsci.num.color=Color(1,1,1);
        table.insert( self.itemUse,dsci );
    end
end


function DropShopItem:refreshMe(data)
    self.Data=data;

    self:refreshItemUse(data.cost2);

    self.idx_no.text="NO."..data.idx.."_"

    for k,v in pairs(data.reward2) do
        local it={};
        it.id=tonumber(k);
        it.num=tonumber(v);
        self.itemGet:SetItem(it);
    end

    self.limit1.gameObject:SetActive(false);
    self.limit2.gameObject:SetActive(false);
    self.go_buyBtn:SetActive(false);
    self.go_cantBtn:SetActive(false);
    self.go_nullBtn:SetActive(false);
    local limit_type=data.limit_type;
    local limit_num=data.limit_num;
    local buy_state=data.buy_state;

    local leftBuyNum=1000000;
    



    --可以购买
    if buy_state== nil  then
        self.go_buyBtn:SetActive(true);
        --有购买限制
        if limit_type>0 then
            leftBuyNum=limit_num;
            self.limit1.gameObject:SetActive(true);
            self.limit1.text=GetUITransTex(10904).."  <color=#FFFF00>0</color>/"..limit_num;
        end
    else
        --有购买限制
        if limit_type>0 then
            if buy_state.buy_num>=limit_num then
                self.go_nullBtn:SetActive(true);
                self.limit2.gameObject:SetActive(true);
                self.limit2.text=GetUITransTex(10904).."  "..buy_state.buy_num.."/"..limit_num;
            else
                self.go_buyBtn:SetActive(true);
                leftBuyNum=limit_num-buy_state.buy_num;
                self.limit1.gameObject:SetActive(true);
                self.limit1.text=GetUITransTex(10904).."  <color=#FFFF00>"..buy_state.buy_num.."</color>/"..limit_num;
            end
        else
            self.go_buyBtn:SetActive(true);
        end
    end


    --判断数量是否充足
    local isEnough=true;
    local buyNum=100000000;
    if not self.go_nullBtn.activeSelf then
        for i=1,#self.itemUse do
            self.itemUse[i].num.color=Color(1,1,1);
            local data=self.itemUse[i].Data;
            local id=data.id;
            local num=GBIns:getItemCountById(id);
            if num<data.num then
                isEnough=false;
                self.itemUse[i].num.color=Color(1,0,0);
            else
                local canBuyNum=math.floor(num/data.num);
                if canBuyNum<buyNum then
                    buyNum=canBuyNum;
                end
            end
        end
        if not isEnough then
            self.go_buyBtn:SetActive(false);
            self.go_cantBtn:SetActive(true);
        end
    end
    

    
    --计算最多可以买多少个
    self.maxBuyNum=0;
    if isEnough then
        if buyNum <100000000 then
            if leftBuyNum <buyNum then
                buyNum=leftBuyNum
            end
            self.maxBuyNum=buyNum;
        end
    end



end


return DropShopItem