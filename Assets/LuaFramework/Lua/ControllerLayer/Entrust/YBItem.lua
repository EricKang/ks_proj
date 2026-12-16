local YBItem = {}

YBItem.__index = YBItem

local LuaResManager = require("Utils.LuaResManager")
local User = require "Entity.User"

local UnitDic = require "Config.UnitConfig"
local MercenaryDic = require "Config.MercenaryConfig"

function YBItem:Init()
    self.Icon = Util.FindChild(self.transform, "hero"):GetComponent("Image")
    self.Job = Util.FindChild(self.transform, "job"):GetComponent("Image")
    self.Lv = Util.FindChild(self.transform, "lv"):GetComponent("Text")
    self.Name = Util.FindChild(self.transform, "name"):GetComponent("Text")
    self.Cnt = Util.FindChild(self.transform, "Cnt"):GetComponent("Text")

    if self.gameObject:GetComponent("JButton") ~= nil then
        local JB = self.gameObject:GetComponent("JButton")
        JB:SetOnClickLuaCallback(
            function(_jb)
                self.onClick(self)
            end
        )
        JB:SetOnLongPressDownLuaCallback(
            function(_jb)
                self.onClick(self)
            end
        )
    end

    self.Lock = Util.FindChild(self.transform, "Lock").gameObject
    self.Lock:SetActive(false)

    self.go_Get = Util.FindChild(self.transform, "Get").gameObject
    self.go_Get:SetActive(false)
    self.Get_Tex = Util.FindChild(self.go_Get.transform, "t"):GetComponent("Text")

    self.go_select = Util.FindChild(self.transform, "select").gameObject
    self.go_select:SetActive(false)

    self.Go_Chance = Util.FindChild(self.transform, "go_chance").gameObject
    self.Go_Chance:SetActive(false)
    self.Chance = Util.FindChild(self.transform, "chance"):GetComponent("Text")
end

function YBItem:New(Transform, onClick)
    local self = {}
    setmetatable(self, YBItem)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onClick = onClick
    self.OnLongPress = onClick

    self:Init()
    return self
end

function YBItem:refreshMeYB(_YB, rwjo)
    self.YB = _YB
    self.UID = _YB.mid

    local UnitDic = UnitDic.instance()
    local MercenaryDic = MercenaryDic.instance()

    if _YB.lv < 10 then
        self.Lv.text = "LV0" .. _YB.lv
    else
        self.Lv.text = "LV" .. _YB.lv
    end

    self.HJO = MercenaryDic:getItemCfgWithId(self.YB.mid)
    self.Name.text = MercenaryDic:getItemCfgWithId(self.YB.mid).name
    local spID = "min_" .. self.HJO.id
    
    self.Icon.sprite = DD.HeroAtlas:get_Item(spID)

    if rwjo and rwjo.recmd_type == 3 then
        self.Job.sprite =  DD.SkillAtlas["attr_".. self.HJO.element];
    else
        self.Job.sprite = DD.Atlas:get_Item("b" .. self.HJO.class)
    end

    self.JobID = self.HJO.class
    self.LvNum = _YB.lv

    self.Cnt.gameObject:SetActive(false)
end

function YBItem:refreshMeHero(_Hero, rwjo)
    self.Hero = _Hero
    self.UID = _Hero.hid

    local UnitDic = UnitDic.instance()

    if self.Hero.lv < 10 then
        self.Lv.text = "LV0" .. self.Hero.lv
    else
        self.Lv.text = "LV" .. self.Hero.lv
    end

    self.HJO = UnitDic:getCfgWithId(self.Hero.hid)
    if self.HJO == nil then
        self.JobID = 0
        self.LvNum = 0
        self.go_Get:SetActive(false)
        return self
    end
    self.Name.text = self.HJO.name
    local spID = "s_" .. self.HJO.sid

    if rwjo and rwjo.recmd_type == 3 then
        self.Job.sprite =  DD.SkillAtlas["attr_".. self.HJO.element];
    else
        self.Job.sprite = DD.Atlas:get_Item("b" .. self.HJO.job)
    end

    if DD.HeroAtlas:ContainsKey(spID) then
        self.Icon.sprite = DD.HeroAtlas:get_Item(spID)
    end

    self.JobID = self.HJO.job
    self.LvNum = self.Hero.lv
    self.go_Get:SetActive(false)
    self.Cnt.gameObject:SetActive(false)
end

function YBItem:MakeSelected(_bool)
    self.go_select:SetActive(_bool)
end

--锁定状态
function YBItem:SetLock(_bool)
    self.Lock:SetActive(_bool)
end

--获取成功率
function YBItem:SetChose(num)
    self.Go_Chance:SetActive(true)
    local opStr = "+"
    if num < 0 then
        opStr = ""
    end
    self.Chance.text = opStr .. string.format("%.1f", num) .. "%"
    self.ChanceNum = num

    -- self.Go_Chance:SetActive(true)

    -- for i, v in pairs(_Recmds) do
    --     if v < 10000 then
    --         if v == self.JobID then
    --             self.ChanceNum = self.ChanceNum + _Chance[2] / 3
    --             break
    --         end
    --     else
    --         if v == self.UID then
    --             self.ChanceNum = self.ChanceNum + _Chance[2] / 3
    --             break
    --         end
    --     end
    -- end
    -- local LV = self.LvNum
    -- if LV > _level then
    --     LV = _level
    -- end

    -- self.ChanceNum = self.ChanceNum + (_Chance[3] / 3) * (LV / _level)

    -- if self.ChanceNum > 100 then
    --     self.ChanceNum = 100
    -- end
    -- self.Chance.text = "+" .. string.format("%.1f", self.ChanceNum .. "") .. "%"
end

--改变 可招募/出战中 状态
function YBItem:SetGet(_bool, _index)
    self.go_Get:SetActive(_bool)
    if _bool then
        if _index == 1 then
            self.Get_Tex.text = GetUITransTex(10462)
        else
            self.Get_Tex.text = GetUITransTex(10309)
        end
    end
end

--设置数量
function YBItem:SetCnt(_Num)
    self.Cnt.gameObject:SetActive(true)
    self.Cnt.text = "x" .. _Num
end

return YBItem
