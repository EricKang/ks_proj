local CharSkillUpItem = {}


CharSkillUpItem.__index = CharSkillUpItem
local SkillDic=require("Config.SkillConfig")

function CharSkillUpItem:New(go) 
    local self = {};    
    setmetatable(self, CharSkillUpItem);

    self.gameObject = go;
    self.transform = go.transform;

    self.icon = self.transform:Find("icon"):GetComponent("Image");
    self.lv = self.transform:Find("lv"):GetComponent("Text");

    return self;
end

function CharSkillUpItem:SetItem(type,id,lv)
    self.lv.text="Lv."..lv;

    if type==1 then
        --技能id
        local skJo=SkillDic.instance():getConfigWithId(id);
        self.icon.sprite=DD.SkillAtlas[skJo.icon];
    else
        --角色id
        local skillImg = "s_" ..id;
        self.icon.sprite=DD.HeroAtlas[skillImg];
    end

end



return CharSkillUpItem