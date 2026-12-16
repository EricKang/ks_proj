local BossRewardPageItem = {
}

BossRewardPageItem.__index = BossRewardPageItem;


local ItemDic = require "Config.ItemDic"

function BossRewardPageItem:New(go)
    local self = {}; 
    setmetatable(self, BossRewardPageItem); 


    self.gameObject = go;
    self.transform = self.gameObject.transform;

    local tr=self.transform;

    self.lv = self.transform:Find("lv"):GetComponent("Text")


    self.itemList = {};
    for i = 1,6 do
        local pi = self.transform:Find("items/h".. i);
        local item={};
        item.gameObject=pi.gameObject;
        item.jid=0;
        item.icon=pi:Find("img"):GetComponent("Image")
        item.num=pi:Find("num"):GetComponent("Text")
        item.idx=pi:Find("tt"):GetComponent("Text")
        item.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            InfoBox:ShowContentBig(item.jid);
        end);

        table.insert( self.itemList, item);
    end

    return self;
end


function BossRewardPageItem:SetItem(info)
    self.info=info;

    local tt2=info.idx2;

    if tt2>=99999 then
        tt2="???"
    end

    self.lv.text=""..info.idx1.." - "..tt2

    for i=1,6 do
        self.itemList[i].gameObject:SetActive(false);
    end

    local idx=1;
    for k,v in pairs(info.its) do
        self.itemList[idx].gameObject:SetActive(true);

        local IJO = ItemDic.instance():getItemCfgWithId(k)
        self.itemList[idx].jid=tonumber(k);
        self.itemList[idx].num.text=""..v
        self.itemList[idx].idx.text=""..idx;
        self.itemList[idx].icon.sprite=DD.SkillAtlas:get_Item(IJO.icon);

        idx=idx+1;
    end

end


return BossRewardPageItem