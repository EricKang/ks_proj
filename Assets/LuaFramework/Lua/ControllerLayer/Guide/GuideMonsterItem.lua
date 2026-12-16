local GuideHeroItem = {
    
}

GuideHeroItem.__index = GuideHeroItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"

function GuideHeroItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.Name =Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.go_select = self.transform:Find("content");
    self.go_select.gameObject:SetActive(false);
    self.go_null = self.transform:Find("null");
    self.go_null.gameObject:SetActive(false);

    self.icon = self.go_select:Find("hero"):GetComponent("Image")
    self.icon2 = self.go_null:Find("hero"):GetComponent("Image")

    self.name = self.go_select:Find("name"):GetComponent("Text")
    self.name2 = self.go_null:Find("name"):GetComponent("Text")

    self.rarity = self.go_select:Find("rarity"):GetComponent("Image")
    self.rarity.gameObject:SetActive(false)
    self.rarity2 = self.go_null:Find("rarity"):GetComponent("Image")
    self.rarity2.gameObject:SetActive(false)

    self.job = self.go_select:Find("job"):GetComponent("Image")
    self.job2 = self.go_null:Find("job"):GetComponent("Image")

    self.tr_element = self.go_select:Find("element")
    self.tr_element2 = self.go_null:Find("element")
    self.element = self.go_select:Find("element"):GetComponent("Image")
    self.element2 = self.go_null:Find("element"):GetComponent("Image")


    self.ShowBtn = self.gameObject:GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnGuideHeroItemClick()
    end);
    self.ShowBtn:SetOnLongPressDownLuaCallback(function (_jb)
        self:OnGuideHeroItemLongPress()
    end);

    self.IsInit = true
end

--MJO 图鉴表中配置， id：图鉴表id， sid：关联npc表 id字段
-- HJO NPC表配置， id：npc表中id， sid：spineid
function GuideHeroItem:SetItem_Hero(Transform, _MJO, onClick)
    local self = {}; 
    setmetatable(self, GuideHeroItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.HeroID = _MJO.id;
    self.MJO = _MJO;
    self.HJO = UnitJoConfig.instance():getCfgWithId(_MJO.sid)

    self:Init();
    self.tr_element.gameObject:SetActive(false)
    self.tr_element2.gameObject:SetActive(false)
    if self.MJO == nil or self.HJO == nil then
        return self
    end

    --设置是否拥有该角色
    self:SetOpen(GBIns:isStageUnlock(self.MJO.unlock))
    
    self.name.text =  self.HJO.name;
    self.name2.text =  self.HJO.name;

    local spID = "min_" .. self.HJO.sid
    self.icon.sprite = DD.HeroAtlas[spID];
    self.icon2.sprite = DD.HeroAtlas[spID];

    self.job.sprite = DD.Atlas["b" .. self.HJO.job];
    self.job2.sprite = DD.Atlas["b" .. self.HJO.job];
    self.element.sprite = DD.SkillAtlas["b" .. self.HJO.job];
    self.element2.sprite = DD.SkillAtlas["b" .. self.HJO.job];

    return self; 
end

function GuideHeroItem:OnGuideHeroItemClick()
    self.onClick(self);
end

function GuideHeroItem:OnGuideHeroItemLongPress()
    self.OnLongPress(self);
end

function GuideHeroItem:SetOpen(_bool)
    self.go_select.gameObject:SetActive(_bool);
    self.go_null.gameObject:SetActive(not(_bool))

    if _bool then
        self.IsOpen = true;
    else 
        self.IsOpen = false;
        return self
    end
end

return GuideHeroItem