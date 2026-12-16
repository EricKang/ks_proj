local StoneGetItem = {
}

StoneGetItem.__index = StoneGetItem;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local ParameterDic = require "Config.Parameter"
local ItemDic = require "Config.ItemDic"

function StoneGetItem:Init() 
    if Util.FindChild(self.transform ,"contant") ~= nil then
        self.contant = Util.FindChild(self.transform ,"contant").gameObject
        self.contant:SetActive(true)
    end

    if Util.FindChild(self.transform,"makeSelset") ~= nil then
        self.go_select = Util.FindChild(self.transform,"makeSelset"):GetComponent("Image")
        self.go_select.gameObject:SetActive(false)
    end

    self.bg = Util.FindChild(self.transform ,"bg"):GetComponent("Image")
    self.Icon = Util.FindChild(self.transform ,"icon"):GetComponent("Image")
    self.Icon.gameObject:SetActive(false)

    self.Name = Util.FindChild(self.transform ,"name"):GetComponent("Text")
    self.Num = Util.FindChild(self.transform ,"num"):GetComponent("Text")
    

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
    end

    self.Attrs = {}
    for i=1,6 do
        table.insert( self.Attrs, 0 )
    end
end

function StoneGetItem:SetItem(Transform, onClick)
    local self = {}; 
    setmetatable(self, StoneGetItem); 
    self.transform = Transform;
    self.gameObject = Transform.gameObject;
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self:Init();

    self.MingwenID = 0

    return self; 
end

function StoneGetItem:SetInfo(_go,_MingwenID, _Lv, _Add, onClick)
    self.MingwenID = _MingwenID
    self.Lv = _Lv
    self.Add = _Add
    self.onClick = onClick;
    self.OnLongPress = onClick;
    self.GoInfo = _go;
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

        local ID = self.MingwenID .. "_" .. self.Lv .. "_" .. self.Add 
        self.Count = 0
        if LG.GB.MingwenDic:ContainsKey(ID) then
            self.Count = LG.GB.MingwenDic:get_Item(ID).Count;
        end
        self.Num.text = "拥有 x" .. self.Count
        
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
    end
end

function StoneGetItem:SetLock( _bool)
    self.Lock:SetActive(_bool)
end

function StoneGetItem:SetNumAdd()
    self.SlotCount = 0
    local iter = LG.GB.MingwenSlotDic:GetEnumerator()
    while iter:MoveNext() do
        local itemk = iter.Current.Key
        local itemv = iter.Current.Value

        if self.MingwenID == itemv.MingwenID then
            if self.Lv == itemv.Lv then
                if self.Add == itemv.Add then
                    self.SlotCount = self.SlotCount + 1
                    
                    local arr = string.split( itemk , '_' )
                    self.MID = tonumber(arr[2])
                    self.Mjob = tonumber(arr[1])
                end
            end   
        end
    end
    
    self.Num.text = "拥有 x" .. ( self.Count + self.SlotCount )
end

return StoneGetItem