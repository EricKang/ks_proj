local EventSignItem = {
}

EventSignItem.__index = EventSignItem;


local GBLua = import("Entity.GBLua")

local ItemDic = require "Config.ItemDic"

function EventSignItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.Day =self.transform:Find("index"):GetComponent("Text")
    self.Count =self.transform:Find("num"):GetComponent("Text")
    self.Name =self.transform:Find("name"):GetComponent("Text")
    self.Icon =self.transform:Find("icon"):GetComponent("Image")


    self.go_get=self.transform:Find("get").gameObject;
    self.go_get:SetActive(false);

    self.go_getPs=self.transform:Find("get/qiandao_eff").gameObject;
    self.go_getPs:SetActive(false);

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self:OnItemClick();
        end);
    end

    self.IsInit = true
end

--显示道具信息
function EventSignItem:OnItemClick() 
    InfoBox:ShowContentBig(self.ItemId);
end

function EventSignItem:SetItem(_gameObject, _index, _Iteminfo, onClick, onLongPress)
    local self = {}; 
    setmetatable(self, EventSignItem); 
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
    self.Day.text ="DAY ".. _index
    self.Name.text = self.ItemJO.name
    self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]

    self:SetGet(false)

    return self; 
end


function EventSignItem:SetGet(_bool)
    self.go_get:SetActive(_bool);
end

function EventSignItem:ShowPs()
    self.go_getPs:SetActive(false);
    self.go_getPs:SetActive(true);
end

return EventSignItem