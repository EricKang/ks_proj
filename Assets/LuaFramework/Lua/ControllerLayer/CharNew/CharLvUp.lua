local CharLvUp = {}

CharLvUp.__index = CharLvUp
local EventDispatcher = require("Common.EventDispatcher")
local LvUpItem = import("..Char.LvUpItem")
local UnitJoConfig = require "Config.UnitConfig"
local RoleExpDic = import("Config.data.RoleExp")
local LuaResManager = require("Utils.LuaResManager")
local AttrItemSimple = import("..Char.AttrItemSimple")
local ItemDic = require "Config.ItemDic"
local StarLevelDic = import("Config.data.StarLevel")
local GlobalParameter = import("Config.data.GameConfig")
function CharLvUp:New(go, charController)
    local self = {}
    setmetatable(self, CharLvUp)

    self.gameObject = go
    self.transform = go.transform
    self.charController = charController

    self:InitUI()

    self:Show(false)
    return self
end

function CharLvUp:InitUI()
    self.tws = {}
    self.lastLv = 0
    self.CanAddExpPosion = true
    self.CanAddExpPosionStar = true
    self.oldExpPer = 0
    self.oldfill = 0

    --基础信息
    self.lv = self.transform:Find("lvBg/Lv"):GetComponent("Text")
    self.lv3 = self.transform:Find("lvBg/maxLv"):GetComponent("Text")
    self.tr_attr = self.transform:Find("attrs")
    self.tr_lv = self.transform:Find("lvBg")
    self.go_exp = self.transform:Find("lvBg/exp").gameObject

    self.go_jinyanshengji = self.transform:Find("jinyanshengji").gameObject
    self.go_jinyanshengji:SetActive(false)

    for i = 1, 3 do
        self["expBall_" .. (6 + i)] = self.transform:Find("jinyanqiu" .. i).gameObject
        self["expBallOrgPos" .. (6 + i)] = self.transform:Find("jinyanqiu" .. i).localPosition
        self["expBall_" .. (6 + i)]:SetActive(false)
        self["ballGeneraEff" .. (6 + i)] = self.transform:Find("ballGenerateEff" .. i).gameObject
        self["ballGeneraEff" .. (6 + i)]:SetActive(false)
    end

    self.goExplosion = self.transform:Find("baodian").gameObject
    self.goExplosion:SetActive(false)

    --升级
    --升级特效
    self.LvUpEff_go = self.transform:Find("nengliangcao1").gameObject

    self.skipBtn = self.transform:Find("SkipBtn"):GetComponent("JButton")
    self.skipBtn:SetOnClickLuaCallback(
        function()
            self:OnSkipClick()
        end
    )

    self.btn_lvUp = self.transform:Find("lvUpBtn"):GetComponent("JButton")
    self.btn_lvUp:SetOnClickLuaCallback(
        function()
            self:OnLvUpBtnClick()
        end
    )

    self.btn_refesh = self.transform:Find("refeshBtn"):GetComponent("JButton")
    self.btn_refesh:SetOnClickLuaCallback(
        function()
            self:RefeshAllLvItems()
        end
    )

    self.btnToMax = self.transform:Find("maxBtn"):GetComponent("JButton")
    self.btnToMax:SetOnClickLuaCallback(
        function()
            self:toMax()
        end
    )
 
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.rect_maxBtn = self.transform:Find("maxBtn"):GetComponent("RectTransform")
            self.rect_maxBtn.sizeDelta = Vector2(235.7,self.rect_maxBtn.sizeDelta.y)
        end
    end
    self.rect_exp = self.transform:Find("lvBg/exp/expBg/cover"):GetComponent("Image")
    self.rect_exp2 = self.transform:Find("lvBg/exp/expBg/cover1"):GetComponent("Image")
    self.img_exp_cover = self.transform:Find("lvBg/exp/expBg/expBgCover"):GetComponent("Image")
    self.img_exp_cover.fillAmount = 0

    self.LvMax = self.transform:Find("lvBg/tex2").gameObject

    self.tex_atk = self.transform:Find("attrs/attr1/t"):GetComponent("Text")

    self.tex_attrs = {}
    for i = 1, 5 do
        local go_attr_num = self.transform:Find("attrs/attr" .. i).gameObject
        local attr_num = AttrItemSimple:New(go_attr_num)
        table.insert(self.tex_attrs, attr_num)
    end

    self.tr_lvUpItemsRoot = self.transform:Find("grid/").transform
    self.go_lvUpItem = self.tr_lvUpItemsRoot:Find("LvUpItem").gameObject
    self.go_lvUpItem:SetActive(false)
    self.lvUpItems = {}

    local items = {7, 8, 9}
    for k, v in pairs(items) do
        local itemJo = ItemDic.instance():getItemCfgWithId(v)
        if itemJo.type == 8 then
            local go = newObject(self.go_lvUpItem)
            go:SetActive(true)
            go.transform:SetParent(self.tr_lvUpItemsRoot)
            go.transform.localPosition = Vector3(0, 0, 0)
            go.transform.localScale = Vector3(1, 1, 1)

            local psi =
                LvUpItem:New(
                go,
                function(count, value)
                    return self:onAddPress(count, value)
                end,
                function(exp)
                    self:onDelPress(exp)
                end,
                function(exp)
                    self:onDelAllClick(exp)
                end,
                self.charController
            )
            psi:SetItem(itemJo)
            table.insert(self.lvUpItems, psi)
        end
    end

    self.shengji_eff = self.transform:Find("lvBg/exp/expBg/cover1").gameObject
    self.shengji_eff:SetActive(false)

    --记录位置

    self.InitPos = {}

    --升级
    self.linesgo = self.transform:Find("lines").gameObject
    self.lvgo = self.transform:Find("lvBg").gameObject
    self.lvgirdgo = self.transform:Find("grid").gameObject

    table.insert(self.InitPos, self.linesgo.transform.localPosition)
    table.insert(self.InitPos, self.lvgo.transform.localPosition)
    table.insert(self.InitPos, self.lvgirdgo.transform.localPosition)
    table.insert(self.InitPos, self.tr_attr.transform.localPosition)
    table.insert(self.InitPos, self.btn_refesh.transform.localPosition)
    table.insert(self.InitPos, self.btn_lvUp.transform.localPosition)
    table.insert(self.InitPos, self.btnToMax.transform.localPosition)
end

function CharLvUp:leftmove(x)
    --[[
    self.linesgo.transform.localPosition = self.InitPos[1] + Vector3(1.2 * x, 0, 0)
    self.lvgo.transform.localPosition = self.InitPos[2] + Vector3(0.8 * x, 0, 0)
    self.lvgirdgo.transform.localPosition = self.InitPos[3] + Vector3(0.6 * x, 0, 0)
    self.tr_attr.transform.localPosition = self.InitPos[4] + Vector3(1 * x, 0, 0)
    self.btn_refesh.transform.localPosition = self.InitPos[5] + Vector3(1.3 * x, 0, 0)
    self.btn_lvUp.transform.localPosition = self.InitPos[6] + Vector3(1.5 * x, 0, 0)
    self.btnToMax.transform.localPosition = self.InitPos[7] + Vector3(0.8 * x, 0, 0)

    ]]

end

function CharLvUp:returninit()
        --[[
    self.linesgo.transform.localPosition = self.InitPos[1]
    self.lvgo.transform.localPosition = self.InitPos[2]
    self.lvgirdgo.transform.localPosition = self.InitPos[3]
    self.tr_attr.transform.localPosition = self.InitPos[4]
    self.btn_refesh.transform.localPosition = self.InitPos[5]
    self.btn_lvUp.transform.localPosition = self.InitPos[6]
    self.btnToMax.transform.localPosition = self.InitPos[7]
    ]]
end

function CharLvUp:RefeshInfo()
    if self.HInfo == nil then
        return
    end
    self.UnitJoDic = UnitJoConfig.instance()
    self.maxLv = GBIns:getRoleMaxLv(self.HInfo.hid)

    self.lastLv = 0
    local hInfo = self.HInfo
    self.LvMax:SetActive(false)
    --判断当前角色是否是最大值（等级最高，不超过召唤师等级，经验为0）
    if hInfo.lv >= self.maxLv then
        self.LvMax:SetActive(true)
        self.CanAddExpPosion = false
    end

    local heroJo = self.UnitJoDic:getCfgWithId(hInfo.hid)

    self.lv.text = "" .. hInfo.lv
    --self.lv3.text = GetUITransTex(10277) .. "    " .. self.maxLv--self.lv.text .. "/" .. self.maxLv
    self.lv3.text = self.lv.text .. "/" .. self.maxLv

    local e_now = hInfo.exp
    local e_max = RoleExpDic[hInfo.lv].exp
    self.oldExpPer = e_now / e_max
    self.oldfill = self.img_exp_cover.fillAmount

    self.rect_exp.fillAmount = e_now / e_max

    self.img_exp_cover.fillAmount = 0

    self.rect_exp2.fillAmount = 0

    -- if heroJo.attr == 1 then
    self.tex_atk.text = GetUITransTex(10008)
    -- else
    --     self.tex_atk.text = GetUITransTex(10547)
    -- end

    self.tex_attrs[1]:SetAttr("atk", hInfo:CalcHeroProp("atk"), heroJo.attr)
    self.tex_attrs[2]:SetAttr("def1", hInfo:CalcHeroProp("def1"))
    self.tex_attrs[3]:SetAttr("def2", hInfo:CalcHeroProp("def2"))
    self.tex_attrs[4]:SetAttr("luk", hInfo:CalcHeroProp("luk"))
    self.tex_attrs[5]:SetAttr("hp", hInfo:CalcHeroProp("hp"))

    self:RefeshLvUpItems()
    self:SetL_Info()
end

function CharLvUp:SetHeroInfo(info)
    self.HInfo = info
    self:RefeshInfo()
end
function CharLvUp:Show(bool)
    self.gameObject:SetActive(bool)

    if bool then
        self.go_jinyanshengji:SetActive(false)
    end

    if self.HInfo then
        local sl = StarLevelDic[self.HInfo.star2] or {lv = 50}
        self.maxLv = sl.lv
    end
end

function CharLvUp:onDelAllClick(addExpALL)
    self.CanAddExpPosion = true
    self.CanAddExpPosionStar = true
    self:Addexp(-addExpALL)
end

function CharLvUp:onAddPress(count, value)
    local useCount = self:Addexp(count, value)
    EventDispatcher.instance():dispatchEvent("OnLvupAddExpEvent")
    return useCount
end

function CharLvUp:onDelPress(addExp)
    self.CanAddExpPosion = true
    self.CanAddExpPosionStar = true
    self:Addexp(-addExp)
end

function CharLvUp:RefeshLvUpItems()
    --判断当前角色是否是最大值（等级最高，不超过召唤师等级，经验为0）
    if self.HInfo.lv >= GBIns:getRoleMaxLv(self.HInfo.hid) then
        self.CanAddExpPosion = false
    else
        self.CanAddExpPosion = true
        self.CanAddExpPosionStar = true
    end
    self.addExp = 0
    local items = GBIns.items
    for i = 1, #self.lvUpItems do
        local itemId = self.lvUpItems[i].ItJo.id
        if items[tostring(itemId)] ~= nil then
            self.lvUpItems[i]:SetItemNum(items[tostring(itemId)])
        end
    end
end

function CharLvUp:refreshLvUpItemMax()
    for i = 1, #self.lvUpItems do
        local itemId = self.lvUpItems[i].ItJo.id
        self.lvUpItems[i]:refreshMaxNum(GBIns:getItemCountById(itemId))
    end
end

function CharLvUp:OnSkipClick()
    self.charController.canDrag = false

    for i = 1, #self.tws do
        self.tws[i]:Kill()
    end
    self.tws = {}

    self.shengji_eff:SetActive(false)

    local e_now = self.HInfo.exp
    local e_max = RoleExpDic[self.HInfo.lv].exp
    self.oldExpPer = e_now / e_max
    self.oldfill = self.img_exp_cover.fillAmount
    self.img_exp_cover.fillAmount = 0
    self.rect_exp.fillAmount = self.oldExpPer

    self.lv.text = self.lvNow
    self.lv3.text = self.lv.text .. "/" .. self.maxLv

    local hInfo = self.HInfo

    local heroJo = self.UnitJoDic:getCfgWithId(hInfo.hid)

    local ballMoveTime = 0.5
    local ballGenerateTime = 0
    local roleBrightness = 1.2

    local count = 0
    for k, v in pairs(self.useItems) do
        self["ballGeneraEff" .. k]:SetActive(false)
        self["ballGeneraEff" .. k]:SetActive(true)
        -- coroutine.wait(ballGenerateTime)
        self["expBall_" .. k].transform.localPosition = self["expBallOrgPos" .. k]
        self["expBall_" .. k]:SetActive(true)
        local dt = self["expBall_" .. k].transform:DOLocalMove(Vector3(-335, -320, 0), ballMoveTime):SetDelay(count * 0.1):SetEase(Ease.InSine)
        dt:OnComplete(
            funcToTweenAction(
                function()
                    self["expBall_" .. k].transform.localPosition = self["expBallOrgPos" .. k]
                    self["expBall_" .. k]:SetActive(false)
                    self["ballGeneraEff" .. k]:SetActive(false)
                    
                    self.goExplosion:SetActive(false)
                    self.goExplosion:SetActive(true)

                    if k == #self.useItems then
                        local sq = DG.Tweening.DOTween.Sequence()
                        sq:Append(self.charController.heroMat:DOFloat(roleBrightness, "_Brightness", 0.2))
                        sq:Append(self.charController.heroMat:DOFloat(1, "_Brightness", 0.2))
                    end

                end
            )
        )

        count = count + 1
    end

    if self.isLvUp then
        SeManager.Instance:PlaySe("ui_hero_lvup")
    end

    self.transform:DOScaleZ(1, 0):SetDelay(ballMoveTime + (count - 1) * 0.1):OnComplete(
        funcToTweenAction(
            function()
                self.go_jinyanshengji:SetActive(false)
                self.go_jinyanshengji:SetActive(true)
                coroutine.start(
                    function()
                        coroutine.wait(0.1)
                        if self.isLvUp then
                        
                            self.tex_attrs[5]:SetAttr("hp", hInfo:CalcHeroProp("hp"), nil, 1)
                            -- coroutine.wait(0.1)
                            self.tex_attrs[1]:SetAttr("atk", hInfo:CalcHeroProp("atk"), heroJo.attr, 1)
                            -- coroutine.wait(0.1)
                            self.tex_attrs[2]:SetAttr("def1", hInfo:CalcHeroProp("def1"), nil, 1)
                            -- coroutine.wait(0.1)
                            self.tex_attrs[3]:SetAttr("def2", hInfo:CalcHeroProp("def2"), nil, 1)
                            -- coroutine.wait(0.1)
                            self.tex_attrs[4]:SetAttr("luk", hInfo:CalcHeroProp("luk"), nil, 1)
                            coroutine.wait(0.4)
                        end

                        self.isLvUp = false
                        self.charController.canDrag = true
                    end,
                    self.transform
                )
            end
        )
    )

    -- PopTalkBox:SetAttrR(self.tex_attrs)
    -- PopTalkBox:SetLvR(self.lvNow)
    -- PopTalkBox:SetExpR(e_now / e_max)
    -- PopTalkBox:ShowContentTitle(
    --     10016,
    --     2,
    --     function()
    --         -- body
    --         self:SetL_Info()
    --         EventDispatcher.instance():dispatchEvent("OnLvupUIEnd")
    --         self.go_jinyanshengji:SetActive(false);
    --         self.go_jinyanshengji:SetActive(true);
    --     end,
    --     true
    -- )

    LuaResManager:PlayVoice(self.HInfo.hid .. "_lvup")

    self:RefeshLvUpItems()
    self.skipBtn.gameObject:SetActive(false)
end

function CharLvUp:AfterUseItemReq()
    self:OnSkipClick(nil)
end

function CharLvUp:OnLvUpBtnClick()
    if not CANCLICK then
        return
    end

    local _items = {}

    for i = 1, #self.lvUpItems do
        local lui = self.lvUpItems[i]

        if lui.It ~= nil and lui.useNum > 0 then
            _items[tostring(lui.ItJo.id)] = {
                count = lui.useNum,
                var = self.HInfo.hid
            }

            --减掉用去的药水
            if lui.It > lui.useNum then
                lui.It = lui.It - lui.useNum
            else
                lui.It = 0
            end
        end
    end

    self.useItems = _items

    if table.length(_items) > 0 then
        self.shengji_eff:SetActive(false)

        local oldLv = self.HInfo.lv

        GBIns:heroLvUp(
            _items,
            function(data)
                --需要等回调刷新
                local newLv = self.HInfo.lv
                self.isLvUp = newLv > oldLv
                self:AfterUseItemReq()
            end,
            function(str)
                -- PopBox:ShowPopTex(str)
            end
        )

        self.skipBtn.gameObject:SetActive(true)
    else
        PopBox:ShowPopID(20022)
    end
end

function CharLvUp:RefeshAllLvItems()
    if not CANCLICK then
        return
    end

    for i = 1, #self.lvUpItems do
        self.lvUpItems[i]:DelClickAll()
        self.shengji_eff:SetActive(false)
        self.lv.text = self.HInfo.lv
        self.lv3.text = self.lv.text .. "/" .. self.maxLv
    end
end

function CharLvUp:SetL_Info()
    PopTalkBox:SetLvL(self.HInfo.lv)
    local e_now = self.HInfo.exp
    local e_max = RoleExpDic[self.HInfo.lv].exp
    PopTalkBox:SetExpL(e_now / e_max)
    PopTalkBox:SetAttrL(self.tex_attrs)
    PopTalkBox:SetStarL(self.HInfo.star)
end

function CharLvUp:toMax()
    local maxLv = GBIns:getRoleMaxLv(self.HInfo.hid)
    if self.HInfo.lv >= maxLv then
        return
    end
    local needExp = RoleExpDic[self.HInfo.lv].exp - self.HInfo.exp
    for lv = self.HInfo.lv + 1, maxLv - 1 do
        needExp = needExp + RoleExpDic[lv].exp
    end

    local count9 = 0
    local count8 = 0
    local count7 = 0
    local leftExp = 0
    local count8Add = 0
    local count9Add = 0

    count9, leftExp = self:calcExpItemNeed(9, needExp, false, 0)
    count8, leftExp = self:calcExpItemNeed(8, leftExp, false, 0)
    count7, leftExp = self:calcExpItemNeed(7, leftExp, true, 0)
    if leftExp > 0 then
        count8Add, leftExp = self:calcExpItemNeed(8, leftExp, true, count8)
        if leftExp > 0 then
            count9Add, leftExp = self:calcExpItemNeed(9, leftExp, true, count9)
        end
    end

    local useCount8 = count8 + count8Add
    local useCount9 = count9 + count9Add

    self.lvUpItems[1]:setUseNum(count7)
    self.lvUpItems[2]:setUseNum(useCount8)
    self.lvUpItems[3]:setUseNum(useCount9)

    local value7 = ItemDic.instance():getItemCfgWithId(7).value
    local value8 = ItemDic.instance():getItemCfgWithId(8).value
    local value9 = ItemDic.instance():getItemCfgWithId(9).value

    --清理一些状态
    self.lastLv = 0
    self.addExp = 0
    self:Addexp(count7 * value7 + useCount8 * value8 + useCount9 * value9)
    -- print(count9 + count9Add .. "   " .. count8 + count8Add .. "   " .. count7)
end

function CharLvUp:calcExpItemNeed(itemId, exp, doCeil, calcedCount)
    local value = ItemDic.instance():getItemCfgWithId(itemId).value
    local ownCount = GBIns:getItemCountById(itemId) - calcedCount
    local needCount = exp / value
    if needCount > ownCount then
        return ownCount, exp - ownCount * value
    else
        local rsCount = 0
        if doCeil then
            rsCount = CeilNum(needCount)
        else
            rsCount = FloorNum(needCount)
        end
        return rsCount, exp - rsCount * value
    end
end

function CharLvUp:Addexp(count, value)
    local useCount = 0
    local addLv = 0
    local leftExp = self.addExp
    local e_max = RoleExpDic[self.HInfo.lv + addLv].exp
    local e_now = self.HInfo.exp
    if value == nil then
        value = count
        count = 1
    end
    local uptoLimit = false

    for i = 1, count do
        self.addExp = self.addExp + value

        leftExp = leftExp + value

        --动态算等级
        while leftExp + e_now >= e_max do
            addLv = addLv + 1

            leftExp = leftExp - (e_max - e_now)

            e_now = 0
            if self.HInfo.lv + addLv == #RoleExpDic then
                uptoLimit = true
                self.CanAddExpPosion = false
                leftExp = 0
                break
            end

            --判断是否超过召唤师等级
            if self.HInfo.lv + addLv >= GBIns:getRoleMaxLv(self.HInfo.hid) then
                uptoLimit = true
                self.CanAddExpPosion = false
                leftExp = 0
                break
            end
            --判断是否超过星级上限
            local SL = StarLevelDic[self.HInfo.star2]

            if self.HInfo.lv + addLv >= self.maxLv then
                uptoLimit = true
                self.CanAddExpPosionStar = false
                leftExp = 0
                break
            end

            e_max = RoleExpDic[self.HInfo.lv + addLv].exp
        end

        useCount = useCount + 1
        if uptoLimit then
            break
        end
    end

    local exp = useCount * value
    -- luaIdePrintWarn("add exp is :" .. self.addExp .. " left exp is :" .. leftExp .. " add Level is :" .. addLv .. " use count is :" .. useCount)
    self.AddLv = addLv

    self.lvNow = self.HInfo.lv + addLv

    self.add_atk = self.HInfo:CalcHeroPropLvStar("atk", addLv, 0) - self.HInfo:CalcHeroProp("atk")
    self.add_def1 = self.HInfo:CalcHeroPropLvStar("def1", addLv, 0) - self.HInfo:CalcHeroProp("def1")
    self.add_def2 = self.HInfo:CalcHeroPropLvStar("def2", addLv, 0) - self.HInfo:CalcHeroProp("def2")
    self.add_luk = self.HInfo:CalcHeroPropLvStar("luk", addLv, 0) - self.HInfo:CalcHeroProp("luk")
    self.add_hp = self.HInfo:CalcHeroPropLvStar("hp", addLv, 0) - self.HInfo:CalcHeroProp("hp")

    self.tex_attrs[1]:SetAdd(self.add_atk)
    self.tex_attrs[2]:SetAdd(self.add_def1)
    self.tex_attrs[3]:SetAdd(self.add_def2)
    self.tex_attrs[4]:SetAdd(self.add_luk)
    self.tex_attrs[5]:SetAdd(self.add_hp)

    if addLv > 0 then
        self.rect_exp.fillAmount = 0
        self.rect_exp2.fillAmount = leftExp / e_max
    else
        self.rect_exp.fillAmount = self.HInfo.exp / RoleExpDic[self.HInfo.lv].exp
        self.rect_exp2.fillAmount = (self.HInfo.exp + leftExp) / e_max
    end

    self.shengji_eff:SetActive(true)
    self.img_exp_cover.fillAmount = 1.0 - self.oldExpPer

    self.rect_exp.fillAmount = 0

    local expParNow = self.rect_exp2.fillAmount

    local Lv = self.lvNow - self.AddLv

    local perTime = 0.2
    local waitTime = 0

    for i = 1, #self.tws do
        self.tws[i]:Kill()
    end
    self.tws = {}

    local tw = nil
    if exp > 0 then
        if self.lastLv == 0 then
            if self.AddLv == 0 then
                self:ShootLvUpEff()
                self.lv.text = Lv
                local tw1 = self.img_exp_cover:DOFillAmount(1 - expParNow, perTime)
                table.insert(self.tws, tw1)
                self.img_exp_cover.fillAmount = 1 - expParNow
                self.lastLv = Lv
                waitTime = waitTime + 1
            elseif self.AddLv == 1 then
                self:ShootLvUpEff()
                local tw1 =
                    self.img_exp_cover:DOFillAmount(0, perTime):OnComplete(
                    funcToTweenAction(
                        function()
                            self.img_exp_cover.fillAmount = 1
                        end
                    )
                )
                table.insert(self.tws, tw1)
                Lv = Lv + 1
                self.lv.text = Lv
                self.lastLv = Lv

                local tw2 = self.img_exp_cover:DOFillAmount(1 - expParNow, perTime):SetDelay(perTime)
                table.insert(self.tws, tw2)
                waitTime = waitTime + 1
            else
                for ii = 0, (self.AddLv - 1) do
                    local tw1 =
                        self.img_exp_cover:DOFillAmount(0, perTime):OnComplete(
                        funcToTweenAction(
                            function()
                                self.img_exp_cover.fillAmount = 1
                            end
                        )
                    )
                    table.insert(self.tws, tw1)

                    self:ShootLvUpEff()
                    Lv = Lv + 1
                    self.lastLv = Lv
                    self.lv.text = Lv
                    waitTime = waitTime + perTime
                end

                local tw2 = self.img_exp_cover:DOFillAmount(1 - expParNow, perTime):SetDelay(perTime)
                table.insert(self.tws, tw2)
                waitTime = waitTime + 1
            end
        else
            if self.lastLv == self.lvNow then
                self.lv.text = self.lvNow
                self.lastLv = self.lvNow
                local tw1 = self.img_exp_cover:DOFillAmount(1 - expParNow, perTime)
                table.insert(self.tws, tw1)
                self.img_exp_cover.fillAmount = 1 - expParNow

                waitTime = waitTime + 1
            elseif (self.lvNow - self.lastLv) == 1 then
                local tw1 =
                    self.img_exp_cover:DOFillAmount(0, perTime):OnComplete(
                    funcToTweenAction(
                        function()
                            self.img_exp_cover.fillAmount = 1
                        end
                    )
                )
                table.insert(self.tws, tw1)

                self.oldfill = 1 - expParNow
                self:ShootLvUpEff()
                self.lastLv = self.lastLv + 1
                self.lv.text = self.lastLv

                waitTime = waitTime + perTime

                local tw2 = self.img_exp_cover:DOFillAmount(1 - expParNow, perTime):SetDelay(perTime)
                table.insert(self.tws, tw2)
                waitTime = waitTime + 1
            else
                for ii = self.lastLv, (self.lvNow - 1) do
                    local tw1 =
                        self.img_exp_cover:DOFillAmount(0, perTime):OnComplete(
                        funcToTweenAction(
                            function()
                                self.img_exp_cover.fillAmount = 1
                            end
                        )
                    )
                    table.insert(self.tws, tw1)
                    self:ShootLvUpEff()
                    self.lastLv = self.lastLv + 1
                    self.lv.text = self.lastLv
                    waitTime = waitTime + perTime
                end

                local tw2 = self.img_exp_cover:DOFillAmount(1 - expParNow, perTime):SetDelay(perTime)
                table.insert(self.tws, tw2)
                waitTime = waitTime + 1
            end
        end
    elseif exp < 0 then
        local tw2 = self.img_exp_cover:DOFillAmount(1 - expParNow, perTime):SetDelay(waitTime)
        table.insert(self.tws, tw2)
        self.lv.text = self.lvNow
        if self.lastLv == 0 then
            self.lastLv = 0
        else
            self.lastLv = self.lvNow
        end
    end

    return useCount
end

function CharLvUp:ShootLvUpEff()
    self.LvUpEff_go:GetComponent("ParticleSystem"):Play()
    SeManager.Instance:PlaySe("herolvup_up")
end

return CharLvUp
