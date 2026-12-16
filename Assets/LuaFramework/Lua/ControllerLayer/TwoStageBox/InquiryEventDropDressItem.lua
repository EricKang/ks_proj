local InquiryEventDropDressItem = {
}

InquiryEventDropDressItem.__index = InquiryEventDropDressItem;

local DressJoConfig = require "Config.DressConfig"
local SkillJoConfig = require "Config.SkillConfig"
function InquiryEventDropDressItem:New(_go) 
    local self = {}; 
    setmetatable(self, InquiryEventDropDressItem); 

    self.gameObject = _go;
    self.transform = _go.transform 

   self.rarity=self.transform:Find("dress/rarity"):GetComponent("Image");
   self.img=self.transform:Find("dress/d"):GetComponent("Image");
   self.name=self.transform:Find("dress/title"):GetComponent("Text");
   self.content=self.transform:Find("dress/content/Mask/List/mianinfo/desc"):GetComponent("Text");

   self.SkillJoDic = SkillJoConfig.instance()

    return self;  
end


function InquiryEventDropDressItem:Refesh(dressId)
    local DJO = DressJoConfig.instance():getDressById(dressId);

    local spID ="".. dressId .. "_min"
    self.img.sprite = DD.HeroAtlas[spID];

    self.name.text=DJO.name;
    self.rarity.sprite = DD.Atlas["rare" .. DJO.rarity - 2]

    if DJO.p1 > 0 then
        local SJO = self.SkillJoDic:getConfigWithId(DJO.p1);
        self.content.text =  SJO.descr;
    elseif DJO.p2 > 0 then
        local SJO = self.SkillJoDic:getConfigWithId(DJO.p2);
        self.content.text =  SJO.descr;
    end

end


return InquiryEventDropDressItem