local DesignListItem = {
}

DesignListItem.__index = DesignListItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

--[[local ItemDic = require "Config.ItemDic"--]]

function DesignListItem:Init() 
    self.ShowBtn = self.gameObject:GetComponent("JButton");
    self.ShowBtn:SetOnClickLuaCallback(function (_jb)
        self:OnSelectClick()
    end);

    self.go_select = Util.FindChild(self.transform ,"select").gameObject
    self.go_select.gameObject:SetActive(false);

    self.info =Util.FindChild(self.transform ,"info"):GetComponent("Text")
    self.title =Util.FindChild(self.transform ,"title"):GetComponent("Text")
    self.Icon =Util.FindChild(self.transform ,"icon"):GetComponent("Image")

    self.tr_content = Util.FindChild(self.transform ,"content")
    self.not_show = Util.FindChild(self.transform ,"white").gameObject

end

function DesignListItem:SetItem(Transform, _QJO, onClick)
    local self = {}; 
    setmetatable(self, DesignListItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.QJO = _QJO
    self.DesignID = _QJO.id;
    
    self:Init();

    if self.DesignID == 0 then
        return self
    end
            
    self:refreshMe(_QJO)
    
    return self; 
end

function DesignListItem:refreshMe(_QJO)
    self.QJO = _QJO
    self.DesignID = _QJO.id;

    self.Quset = GBIns:getPortraitWithId(self.DesignID)
    --达成
    if self.Quset ~= nil then
        self.not_show:SetActive(false);
    --未达成
    else
        self.not_show:SetActive(true);
    end

    self.title.text = self.QJO.name;
    self.info.text = self.QJO.desc;
    
    self:MakeSelect(false)
end

function DesignListItem:OnSelectClick()
    if not self.not_show.activeSelf then
        --可以选择
        self:onClick(self);
    else
        PopBox:ShowPopID(20028)
        return;
    end
end

function DesignListItem:MakeSelect(bool)
    self.go_select.gameObject:SetActive(bool);
    if bool then
        -- self.tr_content.transform.localPosition = Vector3(-125, 5, 0);
    else
        -- self.tr_content.transform.localPosition = Vector3(-118.5, -2, 0);
    end

end

return DesignListItem