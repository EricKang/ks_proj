local GuideCvItemItem = {
    
}

GuideCvItemItem.__index = GuideCvItemItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"

function GuideCvItemItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.go_select = self.transform:Find("select");
    self.go_select.gameObject:SetActive(false);
    self.go_nonSelect = self.transform:Find("not");
    self.go_nonSelect.gameObject:SetActive(false);

    self.tex1 = self.go_select:Find("bg/tex"):GetComponent("Text")
    self.tex2 = self.go_nonSelect:Find("bg/tex"):GetComponent("Text")

    self.btn1 = self.transform:Find("select/bg/tex/btn"):GetComponent("JButton");
    self.btn1:SetOnClickLuaCallback(function (_jb)
        self:OnBtn1Click()
    end);

    self.btn2 = self.transform:Find("not/bg/tex/btn"):GetComponent("JButton");
    self.btn2:SetOnClickLuaCallback(function (_jb)
        self:OnBtn2Click()
    end);

    self.IsInit = true
end

function GuideCvItemItem:SetCv(Transform, _CJO, onClick)
    local self = {}; 
    setmetatable(self, GuideCvItemItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.CJO = _CJO;

    self:Init();

    if self.CJO == nil then
        return self
    end

    self.tex1.text = _CJO.desc;
    self.tex2.text = _CJO.desc;

    self:SetSelect(false);

    self.gameObject:SetActive(true)

    return self; 
end

function GuideCvItemItem:OnBtn1Click()
    self:SetSelect(false);
end

function GuideCvItemItem:OnBtn2Click()
    self.onClick(self)
end

function GuideCvItemItem:SetSelect(b)
    self.go_select.gameObject:SetActive(b)
    self.go_nonSelect.gameObject:SetActive(not (b))
end

return GuideCvItemItem