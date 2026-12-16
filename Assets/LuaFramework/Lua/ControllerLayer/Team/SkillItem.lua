local SkillItem = {
}

SkillItem.__index = SkillItem;

local User = require "Entity.User"
local SkillConfig = import("Config.SkillConfig")

local DressControllerLayer = require "ControllerLayer.DressControllerLayer"

function SkillItem:Init() 
    self.tex_name = Util.FindChild(self.transform,"name"):GetComponent("Text")
    self.tex_cost = Util.FindChild(self.transform,"lv"):GetComponent("Text")
    self.img_icon = Util.FindChild(self.transform,"icon"):GetComponent("Image")


    self.btnPress = self.transform:GetComponent("JButton");

    self.btnPress:SetOnLongPressDownLuaCallback(handler(self, self.PressDown))
    self.btnPress:SetOnLongPressUpCallback(handler(self, self.PressUp))
end

function SkillItem:SetItem(Transform, onClick)
    local self = {}; 
    setmetatable(self, SkillItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    -- self.ItemId = _ItemID;
    self:Init();
    self.isFinalSkill = false

    return self; 
end

function SkillItem:SetSkill(skillid, jid, hInfo, isFinalSkill)
    local hero = hInfo;
    local sid = skillid;
    local skill = SkillConfig.instance():getConfigWithId(sid);

    self.SkillID = skillid;
    self.JID = jid;
    self.isFinalSkill = isFinalSkill;

    self.tex_name.text = skill.name;

    local skin = "";
    if hero.skin > 0 then
        skin = "_" .. hero.skin;
    end
    if not self.isFinalSkill then
        self.img_icon.sprite = DD.SkillAtlas[skill.icon];
    else
        local id = "sb_"..jid..skin;
        self.img_icon.sprite = DD.HeroAtlas[id]; 
    end
    self.tex_cost.text = skill.cost;
    self.img_icon:SetNativeSize();
end

function SkillItem:OnJobIconPressDown()
    -- var heroJo = AssetMgr.UnitDic[HInfo.Hero.UnitID];
    -- var jobJo = AssetMgr.JobBaseDic[(uint)heroJo.Job];

    -- string str = "<color=#ff0>" + jobJo.JobName + ":</color>" + jobJo.Desc;

    -- InfoBox.ShowContent(str, go.transform.position - new Vector3(0, -1.2f, 0));
end

--点击详情
function SkillItem:PressDown()
    SkillInfoBox:Show(self.JID, self.SkillID)
end

function SkillItem:PressUp()
    -- SkillInfoBox:hideSelf()
end

return SkillItem