local StarUpPanel = {}

local StarUpConfig = import("Config.StarUpConfig")
local NewStarUpItem = import(".NewStarUpItem")
local ItemDic = import("Config.ItemDic")
local Pool = import("Utils.Pool")
local LuaResManager = require("Utils.LuaResManager")
local RoleExpDic = import("Config.data.RoleExp")
local UnitConfig = import("Config.UnitConfig")
local AttrUpItem = import(".AttrUpItem")

StarUpPanel.__index = StarUpPanel

function StarUpPanel:New(tr, charCon)
    local self = {}
    setmetatable(self, StarUpPanel)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.charCon = charCon

    self.upItemArr = {}
    self.expendArr = {}

    local content = tr:Find("content")
    self.content = content.gameObject
    self.max = tr:Find("maxStar").gameObject
    local commonTr = tr:Find("common")
    self.common = commonTr.gameObject

    self.go_jiyintupo = tr:Find("jiyintupo").gameObject
    self.go_jiyintupo:SetActive(false)

    self.attrs = {}
    for i = 1, 5 do
        local aui = AttrUpItem:New(commonTr:Find("attrs/attr" .. i))
        table.insert(self.attrs, aui)
    end

    self.attrAtkText = commonTr:Find("attrs/attr1/t"):GetComponent("Text")

    local nameTr = tr:Find("name")
    self.nameTxt = nameTr:GetComponent("Text")
    self.imgJob = nameTr:Find("jobIconbg/jobIcon"):GetComponent("Image")
    self.jobTxt = nameTr:Find("job"):GetComponent("Text")
    self.img_element = nameTr:Find("element"):GetComponent("Image")
    self.Rarity1 = commonTr:Find("Rarity"):GetComponent("Image")

    self.maxLv = commonTr:Find("lvLimit"):GetComponent("Text")

    self.starName = commonTr:Find("starName"):GetComponent("Text")

    self.arrowGo = commonTr:Find("upItems/arrow").gameObject

    self.starItems = {}
    for i = 1, 4 do
        local starItem = commonTr:Find("starRoot/starItem" .. i).gameObject
        table.insert(self.starItems, starItem)
    end

    for k, v in pairs(self.starItems) do
        v:SetActive(false)
    end

    self.newStarRoot = commonTr:Find("starRoot").gameObject
    self.oldStarRoot = commonTr:Find("oldStar").gameObject

    self.newStarRoot:SetActive(false)
    self.oldStarRoot:SetActive(true)

    self.img_stars = {}
    for i = 1, 6 do
        local pp = commonTr:Find("oldStar/star" .. i):GetComponent("Image")
        table.insert(self.img_stars, pp)
    end

    local showBoxBtn = commonTr:Find("showBoxBtn")
    self.showBoxBtn = showBoxBtn.gameObject
    local showBoxJBT = self.showBoxBtn:GetComponent("JButton")
    showBoxJBT:SetOnClickLuaCallback(handler(self, self.onShowBoxClick))

    self.btnRareFrame = showBoxBtn:Find("rareFrame"):GetComponent("Image")
    self.btnAdd = showBoxBtn:Find("add")
    self.btnIcon = showBoxBtn:Find("icon"):GetComponent("Image")
    self.rarityTxt = showBoxBtn:Find("rarity"):GetComponent("Text")

    self.needNum = showBoxBtn:Find("needNum"):GetComponent("Text")

    self.item = content:Find("item").gameObject
    self.item:SetActive(false)
    local suItem =
        NewStarUpItem:New(
        self.item,
        function(si)
            self:onAddItem(si, 1)
        end,
        function(si)
            self:onAddItem(si, -1)
        end,
        handler(self, self.onRechoose)
    )
    self.itemPool = Pool:New(suItem, 50, 2)

    local expendBox = content:Find("expendBox")
    self.expendBox = expendBox.gameObject
    self.expendRoot = expendBox:Find("scroll/Viewport/Content")
    expendBox:Find("btnAuto"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onAutoClick))
    self.autoTxt = expendBox:Find("btnAuto/Text"):GetComponent("Text")
    expendBox:Find("btnConfirm"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBoxConfirm))
    expendBox:Find("btnCancel"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onBoxCancel))
    self.expendNum = expendBox:Find("num"):GetComponent("Text")

    local starUpBtn = commonTr:Find("starUpBtn"):GetComponent("JButton")
    starUpBtn:SetOnClickLuaCallback(handler(self, self.onStarUpClick))
    self.starUpBtn = starUpBtn.gameObject

    local upItems = commonTr:Find("upItems")
    self.upItems = upItems.gameObject
    self.upItemRoot = upItems:Find("Viewport/itemRoot")
    self.upScrollRoot = upItems:Find("Viewport/scrollRoot")

    self.color3 = "<color=#878291>R</color>"
    self.color4 = "<color=#69b5ff>SR</color>"
    self.color5 = "<color=#b069ff>UR</color>"
    self.color6 = "<color=#ffda59>MR</color>"

    self.gameObject:SetActive(true)
    local ld = self.gameObject:GetComponent("LuaDelegateBehavior")
    ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

    self.autoState = 0

    return self
end

function StarUpPanel:AutoChooseCommonItem()
    for k, v in pairs(self.expendArr) do
        local itemJo = ItemDic.instance():getItemCfgWithId(v.itemId)
        if itemJo.rarity == self.hero.Rarity then
            local ownCount = GBIns:getItemCountById(v.itemId)
            local itemLeft = ownCount - v.useCount
            if itemLeft < self.leftCount then
                for i = 1, itemLeft do
                    self:onAddItem(v, 1)
                end
                self.leftCount = self.leftCount - itemLeft
            else
                for i = 1, self.leftCount do
                    self:onAddItem(v, 1)
                end
                break
            end
        end
    end
end
function StarUpPanel:onAutoClick()
    if self.autoState == 0 then
        self.leftCount = self.needCount - self.choosedCount
        for k, v in pairs(self.expendArr) do
            local itemJo = ItemDic.instance():getItemCfgWithId(v.itemId)
            if itemJo.rarity == self.hero.Rarity then
                local ownCount = GBIns:getItemCountById(v.itemId)
                local itemLeft = ownCount - v.useCount
                while true do
                    -- if v.itemId + 7000 == self.hero.hid then
                    --     break
                    -- end
                    if itemLeft < self.leftCount then
                        for i = 1, itemLeft do
                            self:onAddItem(v, 1)
                        end
                        self.leftCount = self.leftCount - itemLeft
    
                        break
                    else
                        for i = 1, self.leftCount do
                            self:onAddItem(v, 1)
                        end
                        break
                    end
                end
            end
        end
        self:AutoChooseCommonItem()
        self:checkAutoBtnState()
    else
        self:clearAllChoose()
        self:checkAutoBtnState()
    end
end

function StarUpPanel:checkAutoBtnState( )
    if self.choosedCount ~= 0 then
        self.autoState = 1
        self.autoTxt.text = GetUITransTex(10172)
    else
        self.autoState = 0
        self.autoTxt.text = GetUITransTex(10836)
    end
end

function StarUpPanel:onBoxCancel()
    self.fragmentList = {}
    self.itemPool:RecycleAll()
    table.Clear(self.upItemArr)
    table.Clear(self.expendArr)

    self.showBoxBtn:SetActive(true)
    self.upItems:SetActive(false)
    self.expendBox:SetActive(false)
    self.common:SetActive(true)
    self.charCon.canDrag = true
end

function StarUpPanel:onBoxConfirm()
    local count = 0
    for k, v in pairs(self.fragmentList) do
        count = count + v
    end
    if count < self.needCount then
        PopBox:ShowPopID(20025)
        return
    end

    self.charCon.canDrag = false

    self.showBoxBtn:SetActive(false)
    self.expendBox:SetActive(false)
    self.common:SetActive(true)
    self.upItems:SetActive(true)
    self.upItemRoot.gameObject:SetActive(false)
    self.upScrollRoot.gameObject:SetActive(false)
    self.arrowGo:SetActive(false)

    local parent = self.upItemRoot

    if table.length(self.fragmentList) > 2 then
        parent = self.upScrollRoot
        self.arrowGo:SetActive(true)
    end
    parent.gameObject:SetActive(true)

    for k, v in pairs(self.upItemArr) do
        self.itemPool:Put(v)
    end

    table.Clear(self.upItemArr)

    for k, v in pairs(self.fragmentList) do
        if v > 0 then
            local it = self.itemPool:Get()
            it.transform:SetParent(parent)
            it.transform.localScale = Vector3(1, 1, 1)
            it.transform.localPosition = Vector3(0, 0, 0)
            it:refreshMe(tonumber(k), 2)
            it:refreshCount(v)
            it:showLock(false)
            table.insert(self.upItemArr, it)
        end
    end
end

function StarUpPanel:Show(b)
    self.gameObject:SetActive(b)
    if not b then
        self.charCon.canDrag = true
    else
        self.go_jiyintupo:SetActive(false)
    end
end

function StarUpPanel:onAddItem(it, num)
    if it.useCount + num < 0 or it.useCount + num > GBIns:getItemCountById(it.itemId) then
        return false
    end

    if self.choosedCount + num < 0 or self.choosedCount + num > self.needCount then
        return false
    end

    self.choosedCount = self.choosedCount + num
    it.useCount = it.useCount + num
    it:refreshCount()
    self.expendNum.text = self.choosedCount .. "<size=22>/<color=#F6F84F>" .. self.needCount .. "</color></size>"

    if self.fragmentList[tostring(it.itemId)] == nil then
        self.fragmentList[tostring(it.itemId)] = 0
    end

    self.fragmentList[tostring(it.itemId)] = self.fragmentList[tostring(it.itemId)] + num
    self:checkAutoBtnState()
    return true
end

function StarUpPanel:clearAllChoose()
    for k, v in pairs(self.expendArr) do
        self:onRemoveAll(v)
    end
end

function StarUpPanel:onRemoveAll(it)
    if self.fragmentList[tostring(it.itemId)] ~= nil then
        self.choosedCount = self.choosedCount - self.fragmentList[tostring(it.itemId)]
        self.fragmentList[tostring(it.itemId)] = 0
    end

    it.useCount = 0
    it:refreshCount()
    self.expendNum.text = self.choosedCount .. "<size=22>/<color=#F6F84F>" .. self.needCount .. "</color></size>"
end

function StarUpPanel:onRechoose(it)
    self.expendBox:SetActive(true)
    self.common:SetActive(false)
    self.charCon.canDrag = false
end

function StarUpPanel:SetTalkBox_Info()
    local hInfo = self.hero
    PopTalkBox:SetLvL(hInfo.lv)
    PopTalkBox:SetLvR(hInfo.lv)
    local e_now = hInfo.exp
    local e_max = RoleExpDic[hInfo.lv].exp
    PopTalkBox:SetExpL(e_now / e_max)
    PopTalkBox:SetExpR(e_now / e_max)
    PopTalkBox:SetRarity(DD.Atlas["rrare" .. self.hero.Rarity - 2])
end

function StarUpPanel:refreshMe(hero, afterStarUp)
    self.hero = hero

    local heroJo = UnitConfig.instance():getCfgWithId(self.hero.hid)
    self.nameTxt.text = heroJo.name
    self.jobTxt.text = heroJo.job_name
    self.imgJob.sprite = DD.Atlas["b" .. heroJo.job]
    self.img_element.sprite = DD.SkillAtlas["attr_" .. heroJo.element]
    -- if heroJo.attr == 2 then
    --     self.attrAtkText.text = GetUITransTex(10547)
    -- else
    -- end
    self.attrAtkText.text = GetUITransTex(10008)

    self.showBoxBtn:SetActive(true)
    self.upItems:SetActive(false)
    self.expendBox:SetActive(false)
    self.common:SetActive(true)
    self.itemPool:RecycleAll()
    table.Clear(self.upItemArr)
    table.Clear(self.expendArr)

    self.fragmentList = {}

    self.Rarity1.sprite = DD.Atlas["rrare" .. self.hero.Rarity - 2]

    self:SetTalkBox_Info()

    local mLv = GBIns:getRoleMaxLv(self.hero.hid)
    self.maxLv.text = "LV " .. self.hero.lv .. "/" .. mLv

    local star2 = self.hero.star2

    for i = 1, star2 do
        self.img_stars[i].sprite = DD.Atlas["star2"]
    end
    for i = star2 + 1, 6 do
        self.img_stars[i].sprite = DD.Atlas["star1"]
    end

    local cfg = StarUpConfig.instance():getCfgById(star2)
    -- for k, v in pairs(self.starItems) do
    --     v:SetActive(false)
    -- end

    -- local subStarCount = StarUpConfig.instance():getStarSubCount(cfg.star)
    -- self.starName.text = cfg.name
    -- local subStar = cfg.sub_star
    -- for i = 1, subStarCount do
    --     self.starItems[i]:SetActive(true)
    --     local img = self.starItems[i].transform:Find("img"):GetComponent("Image")
    --     if i <= subStar then
    --         img.sprite = DD.SkillAtlas["star" .. cfg.star .. "_1"]
    --     else
    --         img.sprite = DD.SkillAtlas["star" .. cfg.star .. "_0"]
    --     end
    --     img:SetNativeSize()
    -- end

    local gts = {"atk", "def1", "def2", "luk", "hp"}

    local time = nil
    if afterStarUp then
        time = 0.5
    end

    if hero.star2 >= StarUpConfig.instance().MAXSTAR then
        self.content:SetActive(false)
        self.max:SetActive(true)
        self.showBoxBtn:SetActive(false)
        self.starUpBtn:SetActive(false)
        for k, v in pairs(self.attrs) do
            v:setMax(hero:CalcHeroProp(gts[k]), k == 5, time)
        end
    else
        self.content:SetActive(true)
        self.showBoxBtn:SetActive(true)
        self.starUpBtn:SetActive(true)
        self.max:SetActive(false)
        
        for k, v in pairs(self.attrs) do
            v:setAttr(hero:CalcHeroProp(gts[k]), hero:CalcHeroPropLvStar(gts[k], 0, 0, 1), time)
        end

        self.btnRareFrame.sprite = DD.SkillAtlas["Item_rarity" .. self.hero.Rarity]

        self.rarityTxt.text = self["color" .. self.hero.Rarity]

        if cfg.cost_type == 2 then
            self.btnAdd.gameObject:SetActive(true)
            self.btnIcon.gameObject:SetActive(false)
            self.needNum.text = cfg.cost_count
        elseif cfg.cost_type == 2 then
            self.btnAdd.gameObject:SetActive(false)
            self.btnIcon.gameObject:SetActive(true)
            local itemId = tonumber(self.hero.hid) % 10000 + 3000
            local itemJo = ItemDic.instance():getItemCfgWithId(itemId)
            self.btnIcon.sprite = DD.SkillAtlas[itemJo.icon]
            local ownCount = GBIns:getItemCountById(itemId)
            self.needNum.text = ownCount .. "<size=24>/<color=#F6F84F>" .. cfg.cost_count .. "</color></size>"
            local useCount = 0
            if ownCount < cfg.cost_count then
                useCount = ownCount
            else
                useCount = cfg.cost_count
            end
            self.fragmentList[tostring(itemId)] = useCount
        end

        self.needCount = cfg.cost_count
    end
end

function StarUpPanel:onShowBoxClick()
    if not CANCLICK then
        return
    end

    if self.hero ~= nil then
        local cfg = StarUpConfig.instance():getCfgById(self.hero.star2)
        if cfg.cost_type == 2 then
            self:showBox()
        elseif cfg.cost_type == 2 then
            local itemId = tonumber(self.hero.hid) % 10000 + 3000
            InfoBox:ShowContentBig(itemId)
        end
    end
end

function StarUpPanel:showBox(cfg)
    self.expendBox:SetActive(true)
    self.common:SetActive(false)
    self.charCon.canDrag = false
    self.expendNum.text = 0 .. "<size=22>/<color=#F6F84F>" .. self.needCount .. "</color></size>"
    self.choosedCount = 0
    self:checkAutoBtnState()

    local items = ItemDic.instance():getItemsByType(12)
    local showList = {}
    for k, v in pairs(items) do
        -- if (v.value ~= nil or tonumber(v.rarity) == self.hero.Rarity) and GBIns:getItemCountById(v.id) > 0 then
        if (v.value == nil and v.rarity == self.hero.Rarity) or v.value == self.hero.hid then
            table.insert(showList, v)
        end
    end

    table.sort(
        showList,
        function(a, b)
            local aWeight = a.id
            local bWeight = b.id

            if a.value == nil then
                aWeight = aWeight - 5000
            end
            if b.value == nil then
                bWeight = bWeight - 5000
            end

            if a.value == self.hero.hid then
                aWeight = aWeight - 10000
            end

            if b.value == self.hero.hid then
                bWeight = bWeight - 10000
            end

            if tonumber(a.rarity) == self.hero.Rarity then
                aWeight = aWeight - 5000
            end

            if tonumber(b.rarity) == self.hero.Rarity then
                bWeight = bWeight - 5000
            end
            return aWeight < bWeight
        end
    )

    for k, v in pairs(self.expendArr) do
        self.itemPool:Put(v)
    end
    table.Clear(self.expendArr)

    for k, v in pairs(showList) do
        local it = self.itemPool:Get()
        it.transform:SetParent(self.expendRoot)
        it.transform.localScale = Vector3(1, 1, 1)
        it.transform.localPosition = Vector3(0, 0, 0)
        it.transform:SetAsLastSibling()
        it:refreshMe(tonumber(v.id), 1)
        it:showLock(tonumber(v.rarity) ~= self.hero.Rarity)
        table.insert(self.expendArr, it)
    end
end

function StarUpPanel:onStarUpClick()
    local count = 0
    for k, v in pairs(self.fragmentList) do
        count = count + v
    end
    if count < self.needCount then
        PopBox:ShowPopID(20025)
        return
    end

    self.charCon.canDrag = false
    local hInfo = self.hero
    PopTalkBox:SetAttrByHeroL(hInfo)
    PopTalkBox:SetStarL(hInfo.star2)

    local items = {}
    for k, v in pairs(self.fragmentList) do
        if v > 0 then
            items[k] = v
        end
    end

    local cfg = StarUpConfig.instance():getCfgById(self.hero.star2)

    local itemid = tonumber(self.hero.hid) % 10000 + 3000

    local cfgitem = ItemDic.instance():getItemCfgWithId(itemid)
    -- if cfg.cost_type == 2 then
    --     PopTalkBox:ShowContentCharStar(
    --         10048,
    --         self.needCount,
    --         cfgitem.name,
    --         function()
    --             GBIns:heroStarUpNew(
    --                 self.hero.hid,
    --                 json.encode(items),
    --                 handler(self, self.onStarUpSuccess),
    --                 function()
    --                 end
    --             )
    --         end
    --     )
    -- else
    GBIns:heroStarUpNew(
        self.hero.hid,
        json.encode(items),
        handler(self, self.onStarUpSuccess),
        function()
        end
    )
    -- end

    --[[  GBIns:heroStarUpNew(
        self.hero.hid,
        json.encode(items),
        handler(self, self.onStarUpSuccess),
        function()
        end
    )

    --]]
end

function StarUpPanel:onStarUpSuccess()
    self:refreshMe(self.hero, true)
    local hInfo = self.hero
    -- self:AfterHeroStarUPReq()
    SeManager.Instance:PlaySe("ui_hero_starup")
    LuaResManager:PlayVoice(hInfo.hid .. "_lvup")

    self.go_jiyintupo:SetActive(false)
    self.go_jiyintupo:SetActive(true)
    self.charCon.canDrag = true
end

function StarUpPanel:AfterHeroStarUPReq()
    local hInfo = self.hero

    PopTalkBox:SetAttrByHeroR(hInfo)
    PopTalkBox:SetStarR(self.hero.star2)

    local waitTime = 0
    self.transform:DOScaleZ(1, 0):SetDelay(waitTime):OnComplete(
        function()
            PopTalkBox:ShowContentTitle(
                10015,
                3,
                function()
                    self.charCon.canDrag = true
                    self:AfterStarUpAnim()
                    self.go_jiyintupo:SetActive(false)
                    self.go_jiyintupo:SetActive(true)
                end,
                true
            )

        end
    )
end

function StarUpPanel:AfterStarUpAnim()
    local hInfo = self.hero
    -- PopTalkBox:SetAttrByHeroL(hInfo)
    -- PopTalkBox:SetStarL(hInfo.star2)
end

function StarUpPanel:onDestroy()
    self.itemPool:Clear()
end

return StarUpPanel
