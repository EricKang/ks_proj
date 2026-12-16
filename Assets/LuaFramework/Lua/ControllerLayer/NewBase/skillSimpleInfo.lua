local skillSimpleInfo = {}

skillSimpleInfo.__index = skillSimpleInfo

local SkillConfig = import("Config.SkillConfig")

function skillSimpleInfo:New(tr, isUlt)
    local self = {}
    setmetatable(self, skillSimpleInfo)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.img = tr:Find("mask/img"):GetComponent("Image")
    self.desc = tr:Find("desc"):GetComponent("Text")
    self.cost = tr:Find("cost"):GetComponent("Text")
    self.name = tr:Find("name"):GetComponent("Text")
    if tr:Find("cover")~=nil then
        self.element = tr:Find("cover"):GetComponent("Image")
    end
    
    self.isUlt = isUlt

    return self
end

function skillSimpleInfo:setSkill(skillId, hid)
    local cfg = CloneTable(SkillConfig.instance():getConfigWithId(skillId))

    self.name.text = cfg.name
    local val1 = cfg.val1 or ""
    local ex_dmg = cfg.ex_dmg or ""
    local desc = cfg.desc
    local desc1 = string.gsub(desc, "{val1}", val1)
    self.desc.text = string.gsub(desc1, "{ex_dmg}", ex_dmg)

    self.cost.text = cfg.cost
    if not self.isUlt then
        self.img.sprite = DD.SkillAtlas[cfg.icon]
    else
        local id = "sb_" .. hid
        self.img.sprite = DD.HeroAtlas[id]
        self.element.sprite = DD.SkillAtlas["charSkillBg_"..cfg.element]
    end
end

return skillSimpleInfo
