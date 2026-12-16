local CommonItem = {}

CommonItem.__index = CommonItem

local ItemDic = import("Config.ItemDic")

function CommonItem:New(tr) 
    local self = {};    
    setmetatable(self, CommonItem);

    self.transform = tr
    self.gameObject = tr.gameObject

    self.icon = self.transform:Find("img"):GetComponent("Image")
    self.num = self.transform:Find("num"):GetComponent("Text")
    self.name = self.transform:Find("name"):GetComponent("Text")

    return self;
end

function CommonItem:refreshMe(id, count, appointedIcon)
    local itemJo = ItemDic.instance():getItemCfgWithId(id)
    if itemJo then
        if (id == 1 or id == 2) and appointedIcon then
            self.icon.sprite = DD.SkillAtlas[appointedIcon]
        else
            self.icon.sprite = DD.SkillAtlas[itemJo.icon]
        end
        self.num.text = count
        self.name.text = itemJo.name
    end
end

return CommonItem