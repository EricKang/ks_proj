local GachaSearchInfo = {
}

GachaSearchInfo.__index = GachaSearchInfo;

local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"

function GachaSearchInfo:Init(_Transform) 
    local self = {}; 
    setmetatable(self, GachaSearchInfo); 
    self.transform = _Transform;
    --copyBlackBorder(self.transform);
    self.gameObject = _Transform.gameObject;
    self.tex_user = Util.FindChild(self.transform ,"id"):GetComponent("Text")
    self.tex_pos1 = Util.FindChild(self.transform ,"Npos2_1"):GetComponent("Text")
    self.tex_pos2 = Util.FindChild(self.transform ,"Spos2_2"):GetComponent("Text")

    self.tex_char = Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.tex_info = Util.FindChild(self.transform ,"infomaster"):GetComponent("Text")

    self.img_char = Util.FindChild(self.transform ,"hero"):GetComponent("Image")
    self.img_rarity = Util.FindChild(self.transform ,"rarity"):GetComponent("Image")

    return self; 
end

function GachaSearchInfo:SetInfo(mc)
    self:Show(true)
    SeManager.Instance:PlaySe("gacha_find_aim");
    self.tex_user.text = "ID:" .. mc.PlayerName;
    self.tex_info.text = string.format( GetUITransTex(10499),mc.PlayerName);
    self.tex_pos1.text = mc.tex_lock1.text;
    self.tex_pos2.text = mc.tex_lock2.text;

    local hero = UnitJoConfig.instance():getHeroCfgById(mc.HeroId)
    if hero==nil then
        hero = UnitJoConfig.instance():getHeroCfgById(10001)
    end
    local rares = hero.rarity - 2;
    local s = "rare" .. rares;
    self.img_rarity.sprite= DD.Atlas[s];
    local spID = "s_" .. hero.id
    self.img_char.sprite = DD.HeroAtlas[spID];
    self.tex_char.text = hero.name;
end

function GachaSearchInfo:Show(_bool)
    self.gameObject:SetActive(_bool);
end

return GachaSearchInfo