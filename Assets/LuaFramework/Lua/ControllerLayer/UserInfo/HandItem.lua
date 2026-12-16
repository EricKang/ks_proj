local HandItem = {
}

HandItem.__index = HandItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"
local UnitConfig = import("Config.UnitConfig")

local QuestJODic = require "Config.QuestConfig"

function HandItem:Init() 
    if self.inited then
        return
    end

    self.inited = true;
    self.ShowBtn = self.gameObject:GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnSelectClick()
    end);

    self.not_show = Util.FindChild(self.transform ,"white").gameObject
    self.go_select = Util.FindChild(self.transform ,"selectkuang").gameObject
    self.go_select.gameObject:SetActive(false);

    self.icon =Util.FindChild(self.transform ,"img"):GetComponent("Image")

end

function HandItem:SetItem(Transform, _QJO, onClick)
    local self = {}; 
    setmetatable(self, HandItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    
    self:Init();

    self:refreshMe(_QJO)

    return self; 
end

function HandItem:refreshMe(_QJO)
    self.QJO = _QJO
    self.HandID = _QJO.id;


    if self.HandID == 0 then
        return self
    end
            
    self.Quset = GBIns:getPortraitWithId(self.HandID)
    --达成
    if self.Quset ~= nil then
        self.not_show:SetActive(false);
    --未达成
    else
        self.not_show:SetActive(true);
    end

    self.iconid = self.QJO.icon;

    self.icon.sprite = DD.HeroAtlas[self.iconid];
    self:MakeSelect(false)
end

function HandItem:OnSelectClick()
    if not self.not_show.activeSelf then
        --可以选择
        self.onClick(self);
    else
        PopBox:ShowPopTex(self.QJO.desc)
        -- if self.QJO.type==7 then
        --     local unit = UnitConfig.instance():getCfgWithId(self.QJO.var)
        --     if unit then
        --         PopBox:ShowPopID(20059, unit.name or "")
        --     end
        -- else
        --     PopBox:ShowPopID(20187)
        -- end

        return;
    end
    
end

function HandItem:MakeSelect(_bool)
    self.go_select.gameObject:SetActive(_bool);
end
return HandItem