local PvpPraticeShopItem = {
}

PvpPraticeShopItem.__index = PvpPraticeShopItem;
local ItemDic = require "Config.ItemDic"

function PvpPraticeShopItem:New(Transform,buyItem)
    local self = {}; 
    setmetatable(self, PvpPraticeShopItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;


    self.name=self.transform:Find("content/name"):GetComponent("Text");
    self.item=self.transform:Find("content/img"):GetComponent("Image");
    self.num=self.transform:Find("content/num"):GetComponent("Text");
    self.price=self.transform:Find("content/price"):GetComponent("Text");
    self.priceIcon=self.transform:Find("content/priceicon"):GetComponent("Image");

    self.go_clear=self.transform:Find("clear").gameObject;
    self.go_clear:SetActive(false)

    self.go_tehui=self.transform:Find("content/tehui").gameObject;
    self.go_xiangou=self.transform:Find("content/xiangou").gameObject;

    self.go_tehui:SetActive(false)
    self.go_xiangou:SetActive(false)


    self.tex_tehui=self.transform:Find("content/tehui/time"):GetComponent("Text");
    self.tex_xiangou=self.transform:Find("content/xiangou/num"):GetComponent("Text");



    self.Info=nil;

    self.btn3 = self.transform:Find("BuyBtn"):GetComponent("JButton");
    self.btn3:SetOnClickLuaCallback(function (_jb)
        buyItem(self.Info);
    end);


    return self; 
end


function PvpPraticeShopItem:SetItem(info)
    self.Info=info;
    self.num.text="X"..info.count;

    self.price.text=info.cost;

    local itjo = ItemDic.instance():getItemCfgWithId(211);
    self.priceIcon.sprite= DD.SkillAtlas[itjo.icon];

    local itjo2 = ItemDic.instance():getItemCfgWithId(info.itemid);
    self.item.sprite= DD.SkillAtlas[itjo2.icon];
    self.name.text=itjo2.name;

    self.go_tehui:SetActive(false)
    self.go_xiangou:SetActive(false)

    if info.stype==2 then
        self.go_tehui:SetActive(true);
        --
        local startTime=GBIns.ansyPvpShop.refresh_time;
        local serverTime = GBIns:GetServerTime()
        if serverTime <= startTime then
            
        else
            local left = startTime - serverTime
            self.tex_tehui.text = getTimeCommonStr3(left)
        end
    end



    self.go_clear:SetActive(false)
    local buy_states= GBIns.ansyPvpShop.buy_state or {}
    for k,v in pairs(buy_states) do
        if k==tostring(info.id)  then
            self.go_clear:SetActive(true)
        end
    end
    local buy_states_dis=GBIns.ansyPvpShop.buy_state_dis or {};
    for k,v in pairs(buy_states_dis) do
        if k==tostring(info.id)  then
            self.go_clear:SetActive(true)
        end
    end

end


function PvpPraticeShopItem:RefeshTime(startTime)
    
    if self.Info.stype==2 then
        self.go_tehui:SetActive(true);
        
        local serverTime = GBIns:GetServerTime()
        if serverTime <= startTime then
            
        else
            local left = startTime - serverTime
            self.tex_tehui.text = getTimeCommonStr3(left)
        end
    end

end



return PvpPraticeShopItem