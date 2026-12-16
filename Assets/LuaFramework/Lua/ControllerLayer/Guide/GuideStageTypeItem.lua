local GuideStageTypeItem = {
    
}

GuideStageTypeItem.__index = GuideStageTypeItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitJoConfig = require "Config.UnitConfig"

function GuideStageTypeItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.storyt = self.transform:Find("select/t"):GetComponent("Text")
    self.storyt2 = self.transform:Find("not/t"):GetComponent("Text")

    self.go_select = self.transform:Find("select");
    self.go_select.gameObject:SetActive(false);
    self.go_null = self.transform:Find("not");
    self.go_null.gameObject:SetActive(false);

    self.canvas = self.gameObject:GetComponent("CanvasGroup");

    self.ShowBtn = self.gameObject:GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnGuideStageTypeItemClick()
    end);

    self.IsInit = true
end

function GuideStageTypeItem:SetItem(_gameObject, _index, _SJO, onClick)
    local self = {}; 
    setmetatable(self, GuideStageTypeItem); 
    self.transform = _gameObject.transform;
    self.gameObject = _gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.Index = _index;
    self.stageId = _SJO.id;
    self.SJO = _SJO;

    self:Init();

    if self.SJO == nil then
        return self
    end

    if tonumber(string.sub(self.stageId,-2)) >= 10 then
        if self.Index == 1 then
            self.storyt.text = string.sub(self.stageId,1,1) .. "-" .. string.sub(self.stageId,-2) .. "A"
            self.storyt2.text =string.sub(self.stageId,1,1) .. "-" .. string.sub(self.stageId,-2) .. "A"
        else
            self.storyt.text = string.sub(self.stageId,1,1) .. "-" .. string.sub(self.stageId,-2) .. "B"
            self.storyt2.text =string.sub(self.stageId,1,1) .. "-" .. string.sub(self.stageId,-2) .. "B"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               
        end
    else
        if self.Index == 1 then
            self.storyt.text = string.sub(self.stageId,1,1) .. "-0" .. string.sub(self.stageId,-1) .. "A"
            self.storyt2.text =string.sub(self.stageId,1,1) .. "-0" .. string.sub(self.stageId,-1) .. "A"
        else
            self.storyt.text = string.sub(self.stageId,1,1) .. "-0" .. string.sub(self.stageId,-1) .. "B"
            self.storyt2.text =string.sub(self.stageId,1,1) .. "-0" .. string.sub(self.stageId,-1) .. "B"      
        end
    end

    self:SetType(0)
    self:MakeSelect(false)

    return self; 
end

function GuideStageTypeItem:MakeSelect(_bool)
    self.go_select.gameObject:SetActive(_bool);
    self.go_null.gameObject:SetActive(not(_bool));
end

function GuideStageTypeItem:SetType(type)
    if type == 0 then
        self.canvas.alpha = 0.3
        self.go_null.gameObject:SetActive(true);
    elseif type == 1 then
        self.canvas.alpha = 1
        self.go_null.gameObject:SetActive(true);
    end
end

function GuideStageTypeItem:OnGuideStageTypeItemClick()
    self.onClick(self);
end

return GuideStageTypeItem