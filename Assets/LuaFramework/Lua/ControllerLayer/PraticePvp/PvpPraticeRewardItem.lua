local PvpPraticeRewardItem = {
}

PvpPraticeRewardItem.__index = PvpPraticeRewardItem;
local ItemDic = require "Config.ItemDic"

function PvpPraticeRewardItem:New(Transform)
    local self = {}; 
    setmetatable(self, PvpPraticeRewardItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.rank=self.transform:Find("rank"):GetComponent("Text");
    self.score=self.transform:Find("point"):GetComponent("Text");
    
    self.icon1 = self.transform:Find("reward1/icon"):GetComponent("Image")
    self.icon2 = self.transform:Find("reward2/icon"):GetComponent("Image")
    self.num1 = self.transform:Find("reward1/point"):GetComponent("Text")
    self.num2 = self.transform:Find("reward2/point"):GetComponent("Text")

    return self; 
end


function PvpPraticeRewardItem:SetItem(cfg)
   
    self.rank.text=cfg.id;
    self.score.text=cfg.cond;

    
    if string.IsNullOrEmpty(cfg.rew_item1) then
        self.icon1.gameObject:SetActive(false);
        self.num1.gameObject:SetActive(false);
    else
        self.icon1.gameObject:SetActive(true);
        self.num1.gameObject:SetActive(true);
        local it1=JSToItem(cfg.rew_item1);
        self.num1.text=it1.count
        local itjo1 = ItemDic.instance():getItemCfgWithId(it1.id);
        self.icon1.sprite= DD.SkillAtlas[itjo1.icon];
    end


    if string.IsNullOrEmpty(cfg.rew_item2) then
        self.icon2.gameObject:SetActive(false);
        self.num2.gameObject:SetActive(false);
    else
        self.icon2.gameObject:SetActive(true);
        self.num2.gameObject:SetActive(true);
        local it2=JSToItem(cfg.rew_item2);
        self.num2.text=it2.count
        local itjo2 = ItemDic.instance():getItemCfgWithId(it2.id);
        self.icon2.sprite= DD.SkillAtlas[itjo2.icon];
    end



end


return PvpPraticeRewardItem