local DormDressItem = {
}

DormDressItem.__index = DormDressItem;

local User = require "Entity.User"

local DressConfig = import("Config.DressConfig")
local FavorSkillConfig = import("Config.FavorSkillConfig")

function DormDressItem:Init(Transform) 
    local self = {}; 
    setmetatable(self, DormDressItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;

    self.lock =Util.FindChild(self.transform ,"lock").gameObject
    self.Name =Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.Icon =Util.FindChild(self.transform ,"dress"):GetComponent("Image")

    self.lock = Util.FindChild(self.transform ,"lock").gameObject
    self.lock:SetActive(false)

    self.Point = Util.FindChild(self.transform ,"Point").gameObject
    self.Point:SetActive(false)

    self.Check = Util.FindChild(self.transform ,"Check").gameObject
    self.Check:SetActive(false)
    
    if Util.FindChild(self.transform ,"select") ~= nil then
        self.select = Util.FindChild(self.transform ,"select").gameObject
        self.select:SetActive(false)
    end

    if self.transform:GetComponent("JButton") ~= nil then
        self.transform:GetComponent("JButton"):SetOnClickLuaCallback(function ()
            self.onClick(self)
            self:SetCheck(true)
        end);
    end

    self.Starts = {}
    for i=1,MaxDressStar do
        table.insert( self.Starts, Util.FindChild(self.transform ,"star" .. i):GetComponent("Image"))
    end

    return self; 
end

function DormDressItem:SetItem(_UnitID, _LoveLv, _LoveSLv, dressJo, onClick)
    self.onClick = onClick;

    self.LoveLv = _LoveLv;

    self.DressID = dressJo.id
    local drJo = dressJo;
    local dr = GBIns:getDressByDId(self.DressID);
    
    self.Name.text = drJo.name;

    for i,v in ipairs(self.Starts) do
        v.sprite = DD.Atlas:get_Item("star1");
    end

    local dressSprite = LG.AssetMgr.LoadAbSprite("dress_" .. self.DressID, "" .. self.DressID,"Dress");
    if dressSprite then
        self.Icon.sprite = dressSprite
        self.Icon:SetNativeSize()
    end

    self:SetLock(false)

    if dr ~= nil then
        for i=1,dr.star do
            self.Starts[i].sprite = DD.Atlas:get_Item("star2");
        end
    end

    self.NowDress = nil;
    self.Dresses = {}
    local favorSkillCfgs = FavorSkillConfig.instance():getCfgs()
    
    for itemk, itemv in pairs(favorSkillCfgs) do
        if itemv.type == 4 then
            if _LoveSLv >= itemv.id then
                self.NowDress = itemv
                self.DressLV = itemv.sub_lv 
            end
            table.insert( self.Dresses, itemv )
        end
    end

    for i,v in ipairs(self.Dresses) do
        if self.NowDress == v then
            if i ~= #self.Dresses then
                self.NextDress = self.Dresses[i + 1]
            else
                self.NextDress = nil
            end
        end
    end

    if self.NowDress == nil then
        self:SetLock(true)
        self.DressLV = 0
        self.NextDress = self.Dresses[1]
    else
        self:SetLock(false)
    end

    self.Point:SetActive(false)  
    self:MakeSelect(false)
    
    if self.NextDress ~= nil then
        for itemk, itemv in pairs(favorSkillCfgs) do
            if itemv == self.NextDress then
                if _LoveLv >= self.NextDress.cond then
                    if itemk - 1 == _LoveSLv then
                        self:MakeSelect(true)
                        self.Point:SetActive(true)
                        self:SetLock(false)
                    else
                        self:MakeSelect(false)
                    end   
                end
                
            end
            
        end
    end

end

function DormDressItem:MakeSelect(_bool)
    self.select.gameObject:SetActive(_bool)
end

function DormDressItem:SetLock(_bool)
    self.lock.gameObject:SetActive(_bool)
end

function DormDressItem:SetCheck(_bool)
    self.Check:SetActive(_bool)
end

return DormDressItem