local DormSkillItem = {
}

DormSkillItem.__index = DormSkillItem;

local User = require "Entity.User"

local FavorSkillConfig = import("Config.FavorSkillConfig")

function DormSkillItem:Init(Transform) 
    local self = {}; 
    setmetatable(self, DormSkillItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.lock =Util.FindChild(self.transform ,"lock").gameObject
    self.LV =Util.FindChild(self.transform ,"LV"):GetComponent("Text")
    self.Name =Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.img =Util.FindChild(self.transform ,"img"):GetComponent("Image")
    self.Point =Util.FindChild(self.transform ,"Point").gameObject
    self.Point:SetActive(false)

    if Util.FindChild(self.transform ,"select") ~= nil then
        self.select = Util.FindChild(self.transform ,"select").gameObject
        self.select:SetActive(false)
    end

    self.Check = Util.FindChild(self.transform ,"Check").gameObject
    self.Check:SetActive(false)
    
    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self.onClick(self)
            self:SetCheck(true)
        end);
    end

    return self; 
end

function DormSkillItem:SetItem(_Index, _LoveLv, _LoveSLv, onClick)
    
    self.onClick = onClick;
    self.Index = _Index;
    self.LoveLv = _LoveLv;
    self.LoveSLv = _LoveSLv;

    self.NowSkill = nil;
    self.Skills = {}

    local skills = FavorSkillConfig.instance():getCfgs()
    for itemk, itemv in pairs(skills) do
        if itemv.type == _Index then
            if _LoveSLv >= itemv.id then
                self.NowSkill = itemv
                self.SkillLV = itemv.sub_lv 
            end
            table.insert( self.Skills, itemv )
        end
    end

    for i,v in ipairs(self.Skills) do
        if self.NowSkill == v then
            if i ~= #self.Skills then
                self.NextSkill = self.Skills[i + 1]
            else
                self.NextSkill = nil
            end
        end
    end

    if self.NowSkill == nil then
        self.Point:SetActive(false)  
        self:SetLock(true)
        self.LV.text = "LV.0"
        self.SkillLV = 0
        self.NextSkill = self.Skills[1]
        self.Name.text = self.NextSkill.DescInfos[3]
        self.img.color = Color(255,255,255,255)
    else
        self.Point:SetActive(true)  
        self:SetLock(false)
        self.LV.text = "LV." .. self.SkillLV
        self.Name.text = self.NowSkill.DescInfos[3]
        self.img.color = Color(127,214,245,255)
    end

    self:MakeSelect(false)
    
    if self.NextSkill ~= nil then
        if _LoveLv >= self.NextSkill.cond then
            if self.NextSkill.id - 1 == _LoveSLv then
                self:MakeSelect(true)
                self.Point:SetActive(true)
                self:SetLock(false)
            else
                self:MakeSelect(false)
            end   
        end
    end

end

function DormSkillItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

function DormSkillItem:SetLock(_bool)
    self.lock.gameObject:SetActive(_bool)
    self.img.gameObject:SetActive(not(_bool))
end

function DormSkillItem:SetCheck(_bool)
    self.Check:SetActive(_bool)
end


return DormSkillItem