local PvpRealtimeRewardItem = {
}

PvpRealtimeRewardItem.__index = PvpRealtimeRewardItem;
local ItemDic = require "Config.ItemDic"

function PvpRealtimeRewardItem:New(Transform)
    local self = {}; 
    setmetatable(self, PvpRealtimeRewardItem); 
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


function PvpRealtimeRewardItem:SetItem(cfg)
   
    self.rank.text=cfg.id;
    self.score.text=cfg.name;

    local it1=JSToItem(cfg.reward2);
    self.num1.text=it1.count
    local itjo1 = ItemDic.instance():getItemCfgWithId(it1.id);
    self.icon1.sprite= DD.SkillAtlas[itjo1.icon];


    if cfg.reward== "" then
        self.icon2.gameObject:SetActive(false);
        self.num2.gameObject:SetActive(false);
    else
        self.icon2.gameObject:SetActive(true);
        self.num2.gameObject:SetActive(true);
        local it2=JSToItem(cfg.reward);
        self.num2.text=it2.count
        local itjo2 = ItemDic.instance():getItemCfgWithId(it2.id);
        self.icon2.sprite= DD.SkillAtlas[itjo2.icon];
    end



end


return PvpRealtimeRewardItem