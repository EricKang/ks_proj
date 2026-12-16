local GuideActItem = {
    
}

GuideActItem.__index = GuideActItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local SkillDic= require ("Config.SkillConfig")

function GuideActItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end
    
    self.go_select = self.transform:Find("select");
    self.go_select.gameObject:SetActive(false);
    self.go_null = self.transform:Find("not");
    self.go_null.gameObject:SetActive(false);
    
    self.actname =self.go_select:Find("t"):GetComponent("Text")
    self.actname2 =self.go_null:Find("t"):GetComponent("Text")

    self.ShowBtn = self.gameObject:GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnGuideActItemClick()
    end);

    self.IsInit = true
end

function GuideActItem:SetAct(Transform, _index, _SID, onClick)
    local self = {}; 
    setmetatable(self, GuideActItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;

    self:Init();

    self:MakeSelect(false)
    self.gameObject:SetActive(true)

    if _SID == nil then
        if _index == 1 then
            self.AnimName = "idle";
            self.actname.text = GetUITransTex(10301)
            self.actname2.text = GetUITransTex(10301)
        elseif _index == 2 then
            self.AnimName = "attack";
            self.actname.text = GetUITransTex(10302)
            self.actname2.text = GetUITransTex(10302)
        elseif _index == 6 then
            self.AnimName = "run";
            self.actname.text = GetUITransTex(10303)
            self.actname2.text = GetUITransTex(10303)
        elseif _index == 7 then
            self.AnimName = "victory";
            self.actname.text = GetUITransTex(10304)
            self.actname2.text = GetUITransTex(10304)
        elseif _index == 8 then
            self.AnimName = "fail";
            self.actname.text = GetUITransTex(10305)
            self.actname2.text = GetUITransTex(10305)
        end

        return self
    end

    self.AnimName = _SID .. ""
    local sJo = SkillDic.instance():getConfigWithId(_SID)
    self.actname.text = sJo.name;
    self.actname2.text = sJo.name;

    return self; 
end

function GuideActItem:OnGuideActItemClick()
    self.onClick(self);
end

function GuideActItem:MakeSelect(b)
    self.go_select.gameObject:SetActive(b)
    self.go_null.gameObject:SetActive(not (b))
end

return GuideActItem