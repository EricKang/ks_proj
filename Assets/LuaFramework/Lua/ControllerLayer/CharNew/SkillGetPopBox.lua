local SkillGetPopBox = {}

SkillGetPopBox.__index = SkillGetPopBox

local CharSkillUpItem = import(".CharSkillUpItem")
--local AttrItemSimple= import("..Char.AttrItemSimple");
local PopItem = import("..PopItem.PopItem")
local SkillDic = require("Config.SkillConfig")

function SkillGetPopBox:New(go, onLvUp, charController)
    local self = {}
    setmetatable(self, SkillGetPopBox)

    self.charController = charController
    self.gameObject = go
    self.transform = self.gameObject.transform

    self.IsHaveEnough = false
    self.tex_title = self.transform:Find("title"):GetComponent("Text")
    self.btnTxt = self.transform:Find("ConfirmBtn/title"):GetComponent("Text")

    --固定技能 1
    self.go_static = self.transform:Find("staticSkill").gameObject
    self.skill_static = CharSkillUpItem:New(self.transform:Find("staticSkill/skillItem").gameObject)
    self.tex_static = self.transform:Find("staticSkill/tt"):GetComponent("Text")

    --选择技能 2
    self.go_select = self.transform:Find("selectSkill").gameObject
    self.skill_select = CharSkillUpItem:New(self.transform:Find("selectSkill/skillItem").gameObject)

    self.select_icon1 = self.transform:Find("selectSkill/skill1/icon"):GetComponent("Image")
    self.select_icon2 = self.transform:Find("selectSkill/skill2/icon"):GetComponent("Image")
    self.select_name1 = self.transform:Find("selectSkill/skill1/name"):GetComponent("Text")
    self.select_name2 = self.transform:Find("selectSkill/skill2/name"):GetComponent("Text")

    --大招 3
    self.go_final = self.transform:Find("finalSkill1").gameObject
    self.skill_final = CharSkillUpItem:New(self.transform:Find("finalSkill1/skillItem").gameObject)
    self.tex_final = self.transform:Find("finalSkill1/tt"):GetComponent("Text")

    --属性提升 4
    self.go_attrs = self.transform:Find("finalSkill2").gameObject
    self.skill_attrs = CharSkillUpItem:New(self.transform:Find("finalSkill2/skillItem").gameObject)
    self.tex_attrs = self.transform:Find("finalSkill2/tt"):GetComponent("Text")

    --[[
    self.attrs={};
    for i=1,4 do 
        local go=self.transform:Find("finalSkill2/attr"..i).gameObject;
        local ar=AttrItemSimple:New(go);
        table.insert( self.attrs, ar);
    end
    ]]
    --所需的物品列表
    self.items = {}
    self.go_item = self.transform:Find("items/PopItem").gameObject
    self.go_item:SetActive(false)
    for i = 1, 6 do
        local _go = newObject(self.go_item)
        _go.transform:SetParent(self.go_item.transform.parent)
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0, 0, 0)
        local pi = PopItem:New(_go.transform)
        table.insert(self.items, pi)
    end

    --确认按钮
    local ConfirmBtn = self.transform:Find("ConfirmBtn"):GetComponent("JButton")
    ConfirmBtn:SetOnClickLuaCallback(
        function()
            self:Show(false)
            onLvUp(self.IsHaveEnough)
        end
    )

    --关闭按钮
    local closeBtn = self.transform:Find("white"):GetComponent("JButton")
    closeBtn:SetOnClickLuaCallback(
        function()
            self:Show(false)
        end
    )

    self.gameObject:SetActive(false)

    return self
end

function SkillGetPopBox:Show(b)
    self.gameObject:SetActive(b)
end

function SkillGetPopBox:RefeshItems()
    local suJO = self.suJO

    --需要的道具
    self.IsHaveEnough = true
    for i = 1, #self.items do
        self.items[i].gameObject:SetActive(false)
    end
    local cost_Item = suJO.UnlockItems
    for i = 1, #cost_Item do
        self.items[i].gameObject:SetActive(true)
        self.items[i]:SetItem(cost_Item[i].id, cost_Item[i].count)

        local HasCount = 0
        if GBIns.items[tostring(cost_Item[i].id)] ~= nil then
            HasCount = GBIns.items[tostring(cost_Item[i].id)]
        end

        local c1 = ResetNumber(HasCount, 10000)
        local c2 = ResetNumber(cost_Item[i].count, 10000)

        --道具数量
        if HasCount >= cost_Item[i].count then
            self.items[i].Count.text = "<color=#E6F402FF>" .. c1 .. "</color>/" .. c2
        else
            self.IsHaveEnough = false
            self.items[i].Count.text = "<color=#f00>" .. c1 .. "</color>/" .. c2
        end

        self.items[i].clickBtn:SetOnClickLuaCallback(
            function()
                local count = GBIns:getItemCountById(cost_Item[i].id)
                ItemGetBoxD:RefeshInfo(
                    cost_Item[i].id,
                    count,
                    function()
                        --self:onBack()
                        self.charController.gameObject:SetActive(true)
                        self:RefeshItems()
                    end,
                    function()
                        --self.onBackHome()
                        self.charController:onBackHomeBtnClick()
                    end,
                    function(b)
                        --self:ExJump()
                        self.charController.gameObject:SetActive(b)
                    end
                )
            end
        )
    end
end

function SkillGetPopBox:SetInfo(hid, suJO)
    self:Show(true)

    self.suJO = suJO

    self.go_static:SetActive(false)
    self.go_select:SetActive(false)
    self.go_final:SetActive(false)
    self.go_attrs:SetActive(false)

    --可以选择的技能
    if suJO.type1 == 1 or suJO.type1 == 2 then
        --自动解锁的被动技能
        self.go_select:SetActive(true)
        self.skill_select:SetItem(1, suJO.skill1, 1)
        self.skill_select.gameObject:SetActive(false)

        local skJo1 = SkillDic.instance():getConfigWithId(suJO.skill1)
        self.select_icon1.sprite = DD.SkillAtlas[skJo1.icon]
        self.select_name1.text = skJo1.name

        local skJo2 = SkillDic.instance():getConfigWithId(suJO.skill2)
        self.select_icon2.sprite = DD.SkillAtlas[skJo2.icon]
        self.select_name2.text = skJo2.name

        self.tex_title.text = GetUITransTex(10838)
    elseif suJO.type1 == 3 then
        --大招
        self.go_static:SetActive(true)
        self.skill_static:SetItem(1, suJO.skill1, 1)

        local skJo = SkillDic.instance():getConfigWithId(suJO.skill1)
        self.tex_static.text = skJo.desc

        self.tex_title.text = GetUITransTex(10844)
    elseif suJO.type1 == 5 then
        --属性
        self.go_final:SetActive(true)
        self.skill_final:SetItem(2, hid, 1)

        local skJo = SkillDic.instance():getConfigWithId(suJO.skill1)
        self.tex_final.text = skJo.desc

        self.tex_title.text = GetUITransTex(10844)
    elseif suJO.type1 == 4 then
        self.go_attrs:SetActive(true)
        self.skill_attrs:SetItem(1, suJO.skill1, 1)

        local skJo = SkillDic.instance():getConfigWithId(suJO.skill1)
        self.tex_attrs.text = skJo.desc

        self.tex_title.text = GetUITransTex(10844)
    end

    if suJO.unlock_id <= 6 then
        self.btnTxt.text = GetUITransTex(10346)
    else
        self.btnTxt.text = GetUITransTex(11093)
        self.tex_title.text = GetUITransTex(11094)
    end
    self:RefeshItems()
end

return SkillGetPopBox
