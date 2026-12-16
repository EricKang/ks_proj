local GuideStageItem = {
    
}

GuideStageItem.__index = GuideStageItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"

function GuideStageItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.tex_title = self.transform:Find("blank/t"):GetComponent("Text")
    self.tex_id = self.transform:Find("id"):GetComponent("Text")

    self.bg = self.transform:Find("bgmask/bg"):GetComponent("Image")
    self.hero = self.transform:Find("bgmask/mask/hero"):GetComponent("Image")
    
    self.ShowBtn = self.transform:Find("go_story"):GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnGuideStageItemClick()
    end);

    self.IsInit = true
end

function GuideStageItem:SetItem(_gameObject, _SJO, onClick)
    local self = {}; 
    setmetatable(self, GuideStageItem); 
    self.transform = _gameObject.transform;
    self.gameObject = _gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.stageId = _SJO.id;
    self.SJO = _SJO;

    self:Init();

    if self.SJO == nil then
        return self
    end
    self.tex_title.text = self.SJO.name;

    if tonumber(string.sub(self.stageId,-2)) >= 10 then
        self.tex_id.text = "EP." .. string.sub(self.stageId,-2)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   
    else
        self.tex_id.text = "EP.0" .. string.sub(self.stageId,-1)
    end
    
    self.bg.sprite = LG.AssetMgr.LoadAbSprite("storybg_".. self.SJO.cover_bg, self.SJO.cover_bg, "StoryBg");

    local sp = nil
    if string.IsNullOrEmpty(self.SJO.cover_bg) then
        -- sp = LG.AssetMgr.LoadAbSprite("storyhero_".. self.SJO.cover_npc, self.SJO.cover_npc, "StoryHero");
    end
    
    if sp == nil then
        self.hero.gameObject:SetActive(false);
    else
        self.hero.gameObject:SetActive(true);
        self.hero.sprite = sp;
        self.hero:SetNativeSize();
    end

    self.gameObject:SetActive(true);

    return self; 
end

function GuideStageItem:OnGuideStageItemClick()
    self.onClick(self);
end

return GuideStageItem