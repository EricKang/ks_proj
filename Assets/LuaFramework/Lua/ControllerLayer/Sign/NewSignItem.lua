local NewSignItem = {
}

NewSignItem.__index = NewSignItem;

local User = require "Entity.User"
local GBLua = import("Entity.GBLua")

local ItemDic = require "Config.ItemDic"

function NewSignItem:Init() 
    if self.IsInit ~= nil and self.IsInit == true then
        return
    end

    self.Idx =self.transform:Find("idx"):GetComponent("Text")
    self.Day =self.transform:Find("day"):GetComponent("Text")
    self.Count =self.transform:Find("num"):GetComponent("Text")
    self.Icon =self.transform:Find("icon"):GetComponent("Image")
    self.Icon2 =self.transform:Find("icon1"):GetComponent("Image")

    self.Ps =self.transform:Find("ps").gameObject;
    self.Ps:SetActive(false);

    --self.select = self.transform:Find("select").gameObject
    --self.select:SetActive(false)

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
function NewSignItem:OnItemClick() 
    InfoBox:ShowContentBig(self.ItemId);
end

function NewSignItem:SetItem(_gameObject, _index, _Iteminfo)
    local self = {}; 
    setmetatable(self, NewSignItem); 
    self.transform = _gameObject.transform;
    self.gameObject = _gameObject;

    self.Index = _index
    self.Item = _Iteminfo
    self.ItemId = _Iteminfo.id;

    self:Init();
    
    if _Iteminfo.id == 0 then
        return self;
    end

    self.ItemJO = ItemDic.instance():getItemCfgWithId(self.ItemId);

    self.Count.text = "x".._Iteminfo.count;

    if _index<10 then
        self.Idx.text ="0".. _index
        self.Day.text ="DAY 0".. _index
    else
        self.Idx.text =_index
        self.Day.text ="DAY ".. _index
    end

    self.Icon.sprite = DD.SkillAtlas[self.ItemJO.icon]
    self.Icon2.sprite = self.Icon.sprite
    self.Icon:SetNativeSize() 

    self.Ps:SetActive(false);
    self:MakeSelect(false)
    self:SetGet(false)

    return self; 
end

function NewSignItem:ShowPs()
    self.Ps:SetActive(true);
    self.go_get:SetActive(true);
    self.Idx.gameObject:SetActive(false);
end

function NewSignItem:MakeSelect(_bool)
    --self.select:SetActive(_bool)
end

function NewSignItem:SetGet(_bool)
    self.Idx.gameObject:SetActive(not _bool);
    self.go_get:SetActive(_bool);
    if _bool then
        --self.select:SetActive(false);
    end
end


return NewSignItem