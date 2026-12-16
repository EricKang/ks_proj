local RWSelectItem = {
}

RWSelectItem.__index = RWSelectItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local UnitDic = require "Config.UnitConfig"
local MercenaryDic = require "Config.MercenaryConfig"

function RWSelectItem:Init()     
    self.Icon = Util.FindChild(self.transform ,"img"):GetComponent("Image")
    self.Job = Util.FindChild(self.transform ,"job"):GetComponent("Image")

    if self.gameObject:GetComponent("JButton") ~= nil then
        local JB = self.gameObject:GetComponent("JButton");
        JB:SetOnClickLuaCallback(function (_jb)
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end);
        JB:SetOnLongPressDownLuaCallback(function (_jb)
            if self.onClick ~= nil then
                self.onClick(self)
            end
        end);
    end

    self.Content = Util.FindChild(self.transform ,"Content").gameObject
    self.Content:SetActive(false)

    self.Lock = Util.FindChild(self.transform ,"Lock").gameObject
    self.Lock:SetActive(false)
end

function RWSelectItem:SetItem(Transform, _ID, onClick, rwjo)
    local self = {}; 
    setmetatable(self, RWSelectItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.UID = _ID
    self:Init();

    if _ID == 0 then
        self:SetLock(true)
        return
    end
    
    local UnitDic = UnitDic.instance()
    local MercenaryDic = MercenaryDic.instance()
    
    if self.UID > 30000 then
        self.HJO = MercenaryDic:getItemCfgWithId(self.UID)
        local spID = "min_" .. self.HJO.id; 
        self.Job.sprite = DD.Atlas:get_Item("b" .. self.HJO.class);
        if DD.HeroAtlas:ContainsKey(spID) then
            self.Icon.sprite = DD.HeroAtlas:get_Item(spID);
        end
    else
        self.HJO = UnitDic:getCfgWithId(self.UID);
        local spID = "s_" .. self.HJO.sid; 
        self.Job.sprite = DD.Atlas:get_Item("b" .. self.HJO.job);
        if DD.HeroAtlas:ContainsKey(spID) then
            self.Icon.sprite = DD.HeroAtlas:get_Item(spID);
        end
    end

    if rwjo.recmd_type == 3 then
        self.Job.sprite = DD.SkillAtlas["attr_".. self.HJO.element];
    end

    self.Content:SetActive(true)
    self.Lock:SetActive(false)

    return self; 
end

--锁定状态
function RWSelectItem:SetLock(_bool)
    self.Content:SetActive(not(_bool))
    self.Lock:SetActive(_bool)

    if not(_bool) then
        self.UID = 0
        self.onClick = nil
        self.OnLongPress = nil
    end
end

return RWSelectItem