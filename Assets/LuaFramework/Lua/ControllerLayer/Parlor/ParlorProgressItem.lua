local ParlorProgressItem = {}
local UserParlorExp = require "Entity.UserParlorExp"
ParlorProgressItem.__index = ParlorProgressItem
local UnitJoConfig = require "Config.UnitConfig"
local ItemDic = require "Config.ItemDic"
local RelationHeroItem = import("..Fetter.RelationHeroItem")

function ParlorProgressItem:New(go, pcl)
    local self = {}
    setmetatable(self, ParlorProgressItem)

    self.gameObject = go
    self.transform = self.gameObject.transform

    local tr = self.transform

    self.go_itemCover = tr:Find("itemCover").gameObject

    self.item = tr:Find("item"):GetComponent("Image")
    self.item:GetComponent("JButton"):SetOnClickLuaCallback(
        function()
            self:onGetBtnClick()
        end
    )

    self.progress = tr:Find("line"):GetComponent("Image")
    self.per = tr:Find("per"):GetComponent("Text")
    self.time = tr:Find("time"):GetComponent("Text")
    self.tr_heroRoot = tr:Find("Heros")
    self.go_heroItem = tr:Find("Heros/heroItem").gameObject
    self.go_heroItem:SetActive(false)

    self.go_full = tr:Find("line2").gameObject
    self.go_full:SetActive(false)

    self.UnitJoDic = UnitJoConfig.instance()

    self.pcl = pcl
    self.herolist = {}

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    return self
end

function ParlorProgressItem:GetHeroItem(index)
    for i = index, #self.herolist do
        if not self.herolist[i].gameObject.activeSelf then
            return self.herolist[i]
        end
    end

    local go = newObject(self.go_heroItem)
    go.transform:SetParent(self.tr_heroRoot, false)
    go.transform:SetAsFirstSibling()
    go.transform.localPosition = Vector3(0, 0, 0)
    go.transform.localScale = Vector3(0.8, 0.8, 1)
    go:SetActive(false)
    local tb = RelationHeroItem:New(go)
    table.insert(self.herolist, tb)
    return tb
end

--获取
function ParlorProgressItem:onGetBtnClick()
    if self.canGet == 1 then
        self.canGet = 0
        self.go_itemCover:SetActive(true)

        GBIns:getParlorExpItem(
            self.action_type,
            function(data)
                self.pcl.Progress:RefeshTitle()
            end,
            function()
            end
        )
    else
    end
end

function ParlorProgressItem:SetNull(action_type)
    --金币1，训练营2，基因3，礼物4
    self.action_type = action_type

    local id = 0
    if action_type == 1 then
        id = 2301
    elseif action_type == 2 then
        id = 2302
    elseif action_type == 3 then
        id = 2303
    elseif action_type == 4 then
        id = 2304
    end

    local ItemJO = ItemDic.instance():getItemCfgWithId(id)
    self.item.sprite = DD.SkillAtlas:get_Item(ItemJO.icon)

    self.per.text = "0%"
    self.progress.fillAmount = 0
    self.go_full:SetActive(false)
    self.time.text = ""
end

function ParlorProgressItem:RefeshHero()
    self:CloseALLhero()
    local index = 1
    --角色头像相关
    local heros = self.pcl.heros
    for k, v in pairs(heros) do
        if v ~= nil then
            local unitCfg = UnitJoConfig.instance():getCfgWithId(v.hid)
            if unitCfg.action_type == self.action_type then
                --创建新的对象
                local tb = self:GetHeroItem(index)
                tb.gameObject:SetActive(true)
                tb:SetHeroItem(unitCfg)
                --tb.MakeSelect(tb.IsOpen);
                index = index + 1
            end
        end
    end
end

function ParlorProgressItem:CloseALLhero()
    for i = 1, #self.herolist do
        self.herolist[i].gameObject:SetActive(false)
    end
end

function ParlorProgressItem:SetItem(data)
    self.Ep = nil
    self.State = data.state

    self.go_itemCover:SetActive(true)
    self:RefeshHero()

    self.canGet = data.items

    if data.items == 1 then
        self.go_full:SetActive(true)
        self.per.text = "100%"
        self.progress.fillAmount = 1
        self.time.text = GetUITransTex(10067)
        self.go_itemCover:SetActive(false)
    else
        self.go_full:SetActive(false)
        local ep = UserParlorExp:New()
        ep:setData(data)

        self.Ep = ep

        self:onUpdate()
    end
end

function ParlorProgressItem:onUpdate()
    if self.Ep ~= nil then
        self.per.text = math.floor((self.Ep:getPct() / 100)) .. "%"
        self.progress.fillAmount = (self.Ep:getPct() / 10000)

        if self.State == 0 then
            if self.time.text ~= GetUITransTex(10747) then
                self.time.text = GetUITransTex(10747)
            end
        else
            if self.time.text ~= self.Ep:getLeftTime() then
                self.time.text = self.Ep:getLeftTime()
            end
        end
    end
end

return ParlorProgressItem
