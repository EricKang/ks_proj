local StoneItemModule = {
}

StoneItemModule.__index = StoneItemModule;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local ParameterDic = require "Config.Parameter"
local ItemDic = require "Config.ItemDic"

function StoneItemModule:Init() 
    if Util.FindChild(self.transform ,"contant") ~= nil then
        self.contant = Util.FindChild(self.transform ,"contant").gameObject
        self.contant:SetActive(true)
    end

    if Util.FindChild(self.transform,"makeSelset") ~= nil then
        self.go_select = Util.FindChild(self.transform,"makeSelset"):GetComponent("Image")
        self.go_select.gameObject:SetActive(false)
    end

    self.bg = Util.FindChild(self.contant.transform ,"bg"):GetComponent("Image")
    self.Icon = Util.FindChild(self.transform ,"icon"):GetComponent("Image")

    self.Num = Util.FindChild(self.transform ,"num"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")
    
    if Util.FindChild(self.transform ,"infos") ~= nil then
        self.infos = {}
        for i=1,5 do
             table.insert( self.infos, Util.FindChild(self.transform ,"info" .. i):GetComponent("Text"))   
        end
    end

    if self.gameObject:GetComponent("JButton") ~= nil then
        local JB = self.gameObject:GetComponent("JButton");
        JB:SetOnClickLuaCallback(function (_jb)
            self.onClick(self)
        end);
        -- JB:SetOnLongPressDownLuaCallback(function (_jb)
        --     self.OnLongPress(self)
        -- end);
    end

    if Util.FindChild(self.transform ,"Lock") ~= nil then
        self.Lock = Util.FindChild(self.transform ,"Lock").gameObject
        self.Lock:SetActive(false)

        self.LockLv = Util.FindChild(self.transform ,"locklv"):GetComponent("Text")
    end

    self.Attrs = {}
    for i=1,6 do
        table.insert( self.Attrs, 0 )
    end
end

function StoneItemModule:SetItem(Transform, _ModuleType, _ModuleID, _JobID, onClick)
    local self = {}; 
    setmetatable(self, StoneItemModule); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.ModuleType = _ModuleType;
    self.ModuleID = _ModuleID;
    self.MID = _ModuleID
    self.Mjob = _JobID

    self:Init();

    local Icon = "Smodule_"
    if self.ModuleType == 2 then
        Icon = Icon .. "R"
    elseif self.ModuleType == 1 then
        Icon = Icon .. "B"
    elseif self.ModuleType == 3 then
        Icon = Icon .. "Y"
    else
        Icon = Icon .. "G"
    end  
    self.bg.sprite = DD.Atlas:get_Item(Icon);
    -- self.bg:SetNativeSize() 

    self.go_select.sprite = DD.Atlas:get_Item(Icon .. "_L");
    -- self.go_select:SetNativeSize() 

    return self; 
end

function StoneItemModule:MakeSelected(_bool)
    self.go_select.gameObject:SetActive(_bool);
end

function StoneItemModule:SetInfo(_ID, _MingwenID, _Lv, _Add)
    self.ID = _ID
    self.MingwenID = _MingwenID
    self.Lv = _Lv
    self.Add = _Add
    local stone = GBIns:getStoneById(_ID)
    -- self.Locked = _Locked

    if self.MingwenID == 0 then
        self.Lock:SetActive(false)
        self.contant:SetActive(true)
        self.Icon.gameObject:SetActive(false)
        return self;
    else
        if self.contant ~= nil then
            self.contant:SetActive(true)
        end
    end

    local Parameter = ParameterDic.instance()
    local ItemDic = ItemDic.instance()
    
    self.PJO = Parameter:getItemCfgWithId(self.MingwenID);

    if self.PJO ~= nil then
        self.PJOJ = self.PJO.ParameterAttr[self.Lv]

        self.Count = 0
        
        if stone then
            self.Count = stone.count
        end
        -- if LG.GB.MingwenDic:ContainsKey(ID) then
        --     self.Count = LG.GB.MingwenDic:get_Item(ID).Count;
        -- end
        self.Num.text = "x" .. self.Count
        
        if self.Add == 0 then
            self.Name.text = self.PJO.name;
        elseif self.Add == 1 then
            self.Name.text = self.PJO.name .. " +1";
        elseif self.Add == 2 then
            self.Name.text = self.PJO.name .. " +2";
        end

        self.Icon.sprite = DD.SkillAtlas:get_Item(self.PJOJ.icon);
        self.Icon:SetNativeSize() 
        self.Icon.gameObject:SetActive(true)

        self.Attrs = stone:getAttrs()
    end
end

function StoneItemModule:SetLockInfo( _bool, lv)
    self.Lock:SetActive(_bool)

    if _bool then
        self.LockLv.text = "LV" .. lv 
        self.contant:SetActive(false)
    end

end

return StoneItemModule