local StoneItem = {}

StoneItem.__index = StoneItem

local LuaResManager = require("Utils.LuaResManager")
local User = require "Entity.User"

local ParameterDic = require "Config.Parameter"
local ItemDic = require "Config.ItemDic"

function StoneItem:Init()
    if Util.FindChild(self.transform, "makeSelset") ~= nil then
        self.go_select = Util.FindChild(self.transform, "makeSelset").gameObject
        self.go_select:SetActive(false)
    end

    if Util.FindChild(self.transform, "equip") ~= nil then
        self.go_equip = Util.FindChild(self.transform, "equip").gameObject
        self.go_equip:SetActive(false)
    end

    self.Icon = Util.FindChild(self.transform, "icon"):GetComponent("Image")

    self.Num = Util.FindChild(self.transform, "num"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform, "name"):GetComponent("Text")

    if Util.FindChild(self.transform, "Attrs") ~= nil then
        local tr_attrs = Util.FindChild(self.transform, "Attrs")
        self.infos = {}
        for i = 0, tr_attrs.childCount - 1 do
            table.insert(self.infos, Util.FindChild(tr_attrs:GetChild(i), "num"):GetComponent("Text"))
        end
    end

    if self.gameObject:GetComponent("JButton") ~= nil then
        local JB = self.gameObject:GetComponent("JButton")
        JB:SetOnClickLuaCallback(
            function(_jb)
                self.onClick(self)
            end
        )
    -- JB:SetOnLongPressDownLuaCallback(function (_jb)
    --     self.OnLongPress(self)
    -- end);
    end

    if Util.FindChild(self.transform, "Lock") ~= nil then
        self.Lock = Util.FindChild(self.transform, "Lock").gameObject
        self.Lock:SetActive(false)

    -- self.LockLv = Util.FindChild(self.transform ,"locklv"):GetComponent("Text")
    end

    if Util.FindChild(self.transform, "contant") ~= nil then
        self.contant = Util.FindChild(self.transform, "contant").gameObject
        self.contant:SetActive(true)
    end

    if Util.FindChild(self.transform, "NotGet") ~= nil then
        self.NotGet = Util.FindChild(self.transform, "NotGet").gameObject
        self.NotGet:SetActive(false)
    end

    self.Attrs = {}
    for i = 1, 6 do
        table.insert(self.Attrs, 0)
    end
end

function StoneItem:SetItem(Transform, stone, onClick)
    local self = {}
    setmetatable(self, StoneItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self:Init()
    self.onClick = onClick
    self.OnLongPress = onClick

    self:refreshInfo(stone)
    
    return self
end

function StoneItem:refreshInfo(stone)
    self.ID = stone.id --自增id
    self.MingwenID = stone.mid
    self.Lv = stone.lv
    self.Add = stone.add
    self.Locked = stone.locked
    self.MID = 0
    self.Mjob = 0

    if self.MingwenID == 0 then
        self.Lock:SetActive(false)
        self.contant:SetActive(false)
        return self
    else
        if self.contant ~= nil then
            self.contant:SetActive(true)
        end
    end

    local Parameter = ParameterDic.instance()
    local ItemDic = ItemDic.instance()

    self.PJO = Parameter:getItemCfgWithId(self.MingwenID)

    if self.PJO ~= nil then
        self.PJOJ = self.PJO.ParameterAttr[self.Lv]

        local str = self.MingwenID .. "_" .. self.Lv .. "_" .. self.Add
        local stone = GBIns:getStoneByInfoStr(str)

        self.Count = 0
        if stone then
            self.Count = stone.count
        end

        self.Num.text = "x" .. self.Count

        if self.Add == 0 then
            self.Name.text = self.PJO.name
        elseif self.Add == 1 then
            self.Name.text = self.PJO.name .. " +1"
        elseif self.Add == 2 then
            self.Name.text = self.PJO.name .. " +2"
        end

        self.Icon.sprite = DD.SkillAtlas:get_Item(self.PJOJ.icon)
        self.Icon:SetNativeSize()

        self.Attrs[1] = self.PJOJ.hp
        self.Attrs[2] = self.PJOJ.atk
        self.Attrs[3] = self.PJOJ.def1
        self.Attrs[4] = self.PJOJ.def2
        self.Attrs[5] = self.PJOJ.luck
        self.Attrs[6] = self.PJOJ.crtdmg
        if self.Add == 1 then
            if self.Attrs[5] == nil or self.Attrs[5] == "" then
                self.Attrs[5] = self.PJOJ.ex_luck
            else
                self.Attrs[5] = self.Attrs[5] + self.PJOJ.ex_luck
            end
        elseif self.Add == 2 then
            if self.Attrs[5] == nil or self.Attrs[5] == "" then
                self.Attrs[5] = self.PJOJ.ex_luck
            else
                self.Attrs[5] = self.Attrs[5] + self.PJOJ.ex_luck
            end
            if self.Attrs[6] == nil or self.Attrs[6] == "" then
                self.Attrs[6] = self.PJOJ.ex_crtdmg
            else
                self.Attrs[6] = self.Attrs[6] + self.PJOJ.ex_crtdmg
            end
        end

    end
    if self.go_equip ~= nil then
        self.go_equip:SetActive(false);
        local stone = GBIns:getStoneById(self.ID)
        if stone and #stone.slot > 0 then
            self.go_equip:SetActive(true)
        end
    end

    if self.Lock ~= nil then
        if self.Locked == 0 then
            self.Lock:SetActive(false)
        else
            self.Lock:SetActive(true)
        end
    end
end

function StoneItem:MakeSelected(_bool)
    if self.go_select then
        self.go_select:SetActive(_bool)
    end
end

function StoneItem:AddSlotCount()
    self.SlotCount = 0
    local str = self.MingwenID .. "_" .. self.Lv .. "_" .. self.Add
    local stone = GBIns:getStoneByInfoStr(str)
    self.SlotCount = #stone.slot

    if self.Lock ~= nil then
        if self.Count == 0 and self.SlotCount ~= 0 then
            self.Locked = 1
            self.Lock:SetActive(true)
        end
    end

    self.Num.text = "x" .. (self.Count + self.SlotCount)
    if self.NotGet ~= nil then
        if (self.Count + self.SlotCount) == 0 then
            self.NotGet:SetActive(true)
        else
            self.NotGet:SetActive(false)
        end
    end
end

function StoneItem:SetAttrInfo()
    for i, v in ipairs(self.infos) do
        v.text = ""
        v.transform.parent.gameObject:SetActive(false)
        -- v.text  = "+" .. self.Attrs[i]
    end
    for k, v in pairs(self.Attrs) do
        self.infos[k].text = "+" .. v
        self.infos[k].transform.parent.gameObject:SetActive(true)
    end
end

function StoneItem:SetLockInfo(_bool, lv)
    self.Lock:SetActive(_bool)

    if _bool then
        self.LockLv.text = "角色达到 " .. lv .. " 解锁"
    end
end

return StoneItem
