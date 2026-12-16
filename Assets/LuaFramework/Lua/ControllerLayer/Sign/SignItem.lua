local SimpleItem = {
}

SimpleItem.__index = SimpleItem;

local User = require "Entity.User"
local GBLua = import("Entity.GBLua")

local ItemDic = require "Config.ItemDic"

function SimpleItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.Day =self.transform:Find("index"):GetComponent("Text")
    self.Count =self.transform:Find("num"):GetComponent("Text")
    self.Icon =self.transform:Find("icon"):GetComponent("Image")

    self.select = self.transform:Find("select").gameObject
    self.select:SetActive(false)

    self.go_get=self.transform:Find("get").gameObject;
    self.go_get:SetActive(false);

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:OnItemClick();
        end);
    end

    self.IsInit = true
end

--显示道具信息
function SimpleItem:OnItemClick() 
    InfoBox:ShowContentBig(self.ItemId);
end

function SimpleItem:SetItem(_gameObject, _index, _Iteminfo, onClick, onLongPress)
    local self = {}; 
    setmetatable(self, SimpleItem); 
    self.transform = _gameObject.transform;
    self.gameObject = _gameObject;
    self.onClick = onClick;
    self.onLongPress = onLongPress;
    self.Index = _index
    self.Item = _Iteminfo
    self.ItemId = _Iteminfo.id;

    self:Init();
    
    if _Iteminfo.id == 0 then
        return self;
    end

    self.ItemJO = ItemDic.instance():getItemCfgWithId(self.ItemId);

    self.Count.text = _Iteminfo.count;
    self.Day.text = _index

    self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]
    self.Icon:SetNativeSize() 

    self:MakeSelect(false)
    self:SetGet(false)

    return self; 
end

function SimpleItem:MakeSelect(_bool)
    self.select:SetActive(_bool)
end

function SimpleItem:SetGet(_bool)
    self.go_get:SetActive(_bool);
    if _bool then
        self.select:SetActive(false);
    end
end

-- function SimpleItem:ShowInfo(Function)
--     self.ShowFunction = Function
-- end

-- function SimpleItem:CloseInfo(Function)
--     self.CloseFunction = Function
-- end

return SimpleItem