local TeamSelectSkill = {}

TeamSelectSkill.__index = TeamSelectSkill
local SkillConfig = import("Config.SkillConfig")

function TeamSelectSkill:New(go, isF)
    local self = {}
    setmetatable(self, TeamSelectSkill)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.tex_name = self.transform:Find("name"):GetComponent("Text")
    self.tex_cost = self.transform:Find("lv"):GetComponent("Text")
    
    self.img_icon = self.transform:Find("mask/icon"):GetComponent("Image")
    self.img_element = self.transform:Find("element"):GetComponent("Image")
    if self.transform:Find("costbg/t")~=nil then
        self.cost = self.transform:Find("costbg/t"):GetComponent("Text")
    end
    if self.transform:Find("cover")~=nil  then
       self.cover = self.transform:Find("cover"):GetComponent("Image")
    end
    self.SkillID = 0
    self.JID = 0
    self.isFinalSkill = isF

    self.btnPress = self.transform:GetComponent("JButton")
    if self.btnPress ~= nil then
        self.btnPress:SetOnClickLuaCallback(handler(self, self.onClick))
        self.btnPress:SetOnLongPressDownLuaCallback(handler(self, self.onClick))
    end

    return self
end

function TeamSelectSkill:onClick()
    SkillInfoBox:Show(self.JID, self.SkillID)
end

function TeamSelectSkill:onLongPressUp()
    -- SkillInfoBox:hideSelf()
end

function TeamSelectSkill:GetNewSkillId(hero, oldSkillId)
    --技能解锁
    --[[
    List<SkillUnlockCostJO> UnlockCostJOs = AssetMgr.SkillLvDic[hero.UnitID].UnlockCostJO;
    for (int i = 0; i < UnlockCostJOs.Count; i++)
    {
        var jo = UnlockCostJOs[i];

        if (jo.Exskill == oldSkillId)
        {
            if (jo.Id == hero.C1)
            {
                return jo.Skill;
            }
            if (jo.Id == hero.C2)
            {
                return jo.Skill;
            }
            if (jo.Id == hero.C3)
            {
                return jo.Skill;
            }
            if (jo.Id == hero.C4)
            {
                return jo.Skill;
            }
        }
    }
    ]]
    return oldSkillId
end

function TeamSelectSkill:SetSkill(skillid, jid, hInfo)
    local hero = hInfo
    self.hero = hInfo
    
    -- local sid = self:GetNewSkillId(hero, skillid)
    local sid = skillid
    local skill = SkillConfig.instance():getConfigWithId(sid)

    self.SkillID = sid
    self.JID = jid

    self.tex_name.text = skill.name

    local skin = ""
    if hero and hero.skin > 0 then
        skin = "_" .. hero.skin
    end
    if not self.isFinalSkill then
        self.img_icon.sprite = DD.SkillAtlas[skill.icon]
    else
        local id = "sb_" .. jid .. skin
        self.img_icon.sprite = DD.HeroAtlas[id]
    end
    self.tex_cost.text = skill.cost
    if self.cost~= nil then
        self.cost.text = skill.cost
    end
    if  self.cover~=nil then
        self.cover.sprite = DD.SkillAtlas["charSkillBg_"..skill.element]
    end
    
    --self.img_icon:SetNativeSize()

    self.img_element.sprite =DD.SkillAtlas["attr_" .. skill.element]
end

function TeamSelectSkill:PressDown(go)
    --GB.ShowSkillInfo(SkillID, isFinalSkill, JID,Uuid);
end

function TeamSelectSkill:PressUp(go)
    --GB.HideSkillInfo();
end

return TeamSelectSkill
