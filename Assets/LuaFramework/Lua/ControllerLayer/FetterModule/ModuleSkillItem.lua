local ModuleSkillItem = {}

local SkillConfig = import("Config.SkillConfig")

ModuleSkillItem.__index = ModuleSkillItem

function ModuleSkillItem:New(transform)
    local self = {}
    setmetatable(self, ModuleSkillItem)

    self.gameObject = transform.gameObject
    self.transform = transform

    self.tex_name = transform:Find("name"):GetComponent("Text");
    self.tex_content = transform:Find("t"):GetComponent("Text");
    self.tex_num = transform:Find("num"):GetComponent("Text");
    self.go_select = transform:Find("select").gameObject;
    self.jb = transform:GetComponent("JButton");
    -- self.jb.OnLongPressDown = OnLongPressDown;

    self.go_select:SetActive(false);	

    return self
end

function ModuleSkillItem:SetSkill(skillid, exp)
    local sJo = SkillConfig.instance():getConfigWithId(skillid)
    if sJo then
        self.tex_name.text = sJo.name
        self.tex_content.text = sJo.desc
        self.SkillId = skillid
    end

    self.tex_num.text = exp
end

function ModuleSkillItem:MakeSelect(b)
    self.go_select:SetActive(b)
end

function ModuleSkillItem:onLongPressDown( )
    
end

return ModuleSkillItem
