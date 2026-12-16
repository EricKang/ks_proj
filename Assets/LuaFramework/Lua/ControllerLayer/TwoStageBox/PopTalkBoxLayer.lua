local AsyncUI = require("Utils.AsyncUI")
local PopTalkBoxLayer = {
    isInited = false,
    showClose = true
}

PopTalkBoxLayer.__index = PopTalkBoxLayer

local LuaResManager = require("Utils.LuaResManager")

local MsgboxDic = require("Config.MsgboxDic")
local ItemDic = require "Config.ItemDic"

local AttrItemSimple = require("ControllerLayer.Char.AttrItemSimple")
local AttrItemRefesh = require("ControllerLayer.Char.AttrItemRefresh")
local BdItemSimple = require("ControllerLayer.Dress.BdItemSimple")
local BagItem = require("ControllerLayer.Bag.BagItem")

local PopItem = require("ControllerLayer.PopItem.PopItem")
local PopStone = require("ControllerLayer.PopItem.PopStone")
local PopHero = require("ControllerLayer.PopItem.PopHero")
local PopDress = require("ControllerLayer.PopItem.PopDress")

local DressConfig = import("Config.DressConfig")
local EventBuffItem = import(".EventBuffItem")
local QuestJODic = require "Config.QuestConfig"
local StarUpConfig = import("Config.StarUpConfig")

PopTalkBox = nil
function PopTalkBoxLayer.instance()
    if PopTalkBoxLayer.__instance == nil then
        PopTalkBoxLayer.__instance = PopTalkBoxLayer:New(GameObject.Find("GB/GBCVS").transform, nil)
        PopTalkBox = PopTalkBoxLayer.__instance
    end

    return PopTalkBoxLayer.__instance
end

function PopTalkBoxLayer:New(parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, PopTalkBoxLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = PopTalkBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.PopTalkBoxLayer", AsyncUI.pack(parentTransform, onfinished), onloadcomplete)
end

function PopTalkBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/PopTalkBox"
    }, oncomplete)
end

function PopTalkBoxLayer:afterpreload(parentTransform, onfinished)
    if self.isInited then
        return
    end
    self.isInited = true



    self.onfinished = onfinished

    LuaResManager:loadRes(
        "TwoStage",
        "PopTalkBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    local transform = self.transform

    self.title = transform:Find("title"):GetComponent("Text")
    self.subtitle = transform:Find("subtitle"):GetComponent("Text")

    self.desc = transform:Find("text"):GetComponent("Text")

    self.go_text = transform:Find("text").gameObject
    self.go_Up = transform:Find("content/Up").gameObject
    self.go_Buff = transform:Find("content/CheckBuff").gameObject
    self.go_SelectedBuff = transform:Find("content/SelectedBuff").gameObject
    self.go_refesh = transform:Find("content/RefeshDressSuccess").gameObject
    self.go_refeshCZ = transform:Find("content/RefeshDressCZ").gameObject
    self.go_Fenjie = transform:Find("content/Sell").gameObject
    self.go_Fenjie = transform:Find("content/Sell").gameObject
    self.go_GiftBox = transform:Find("content/GiftBox").gameObject

    local bd1 = self.go_refeshCZ.transform:Find("Left/BdItem")
    self.BDitem1 = BdItemSimple:New(bd1)
    local bd2 = self.go_refeshCZ.transform:Find("Right/BdItem")
    self.BDitem2 = BdItemSimple:New(bd2)

    --[[
    
    self.tr_itemRoot = self.go_GiftBox.transform:Find("items")
    self.go_item = self.tr_itemRoot:Find("BagItem").gameObject
    self.go_item:SetActive(false)

    self.items = {}
    for i = 1, 7 do
        local go = newObject(self.go_item)
        go:SetActive(false)
        go.transform:SetParent(self.tr_itemRoot)
        go.transform.localScale = Vector3(1, 1, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = BagItem:SetItem(go.transform, 0, nil)
        table.insert(self.items, psi)
    end
    
    ]]
    --附件

    self.tr_itemRoot = self.go_GiftBox.transform:Find("items")
    self.go_item = self.tr_itemRoot:Find("PopItem").gameObject
    self.go_item:SetActive(false)

    self.go_hero = self.tr_itemRoot:Find("PopHero").gameObject
    self.go_hero:SetActive(false)

    self.go_dress = self.tr_itemRoot:Find("PopDress").gameObject
    self.go_dress:SetActive(false)

    self.go_stone = self.tr_itemRoot:Find("PopStone").gameObject
    self.go_stone:SetActive(false)

    self.popitems = {}

    --每个创建5个
    for i = 1, 5 do
        local go = newObject(self.go_item)
        go:SetActive(false)
        go.transform:SetParent(self.tr_itemRoot)
        go.transform.localScale = Vector3(1, 1, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = PopItem:New(go.transform)
        table.insert(self.popitems, psi)
    end
    for i = 1, 5 do
        local go = newObject(self.go_dress)
        go:SetActive(false)
        go.transform:SetParent(self.tr_itemRoot)
        go.transform.localScale = Vector3(0.9, 0.9, 1)
        go.transform.localPosition = Vector3(0, 0, 0)
        local psi = PopDress:New(go.transform)
        table.insert(self.popitems, psi)
    end
    --[[
    for i = 1,5 do     
        local go = newObject(self.go_hero);
        go:SetActive(false);
        go.transform:SetParent(self.tr_itemRoot);
        go.transform.localScale =Vector3(0.9,0.9, 1);
        go.transform.localPosition =Vector3(0, 0, 0);
        local psi = PopHero:New(go.transform);
        table.insert( self.popitems, psi )
    end
    for i = 1,5 do     
        local go = newObject(self.go_stone);
        go:SetActive(false);
        go.transform:SetParent(self.tr_itemRoot);
        go.transform.localScale =Vector3(0.85, 0.85, 1);
        go.transform.localPosition =Vector3(0, 0, 0);
        local psi = PopStone:New(go.transform);
        table.insert( self.popitems, psi )
    end
    ]]
    self.go_selectedbuffitem = self.go_SelectedBuff.transform:Find("Buff").gameObject
    self.selectedbuffitems = {}
    for i = 1, 4 do
        local go = newObject(self.go_selectedbuffitem)
        go.transform:SetParent(self.go_SelectedBuff.transform, false)
        go:SetActive(false)
        local bf =
            EventBuffItem:New(
            go,
            i,
            AsyncUI.action(function(idx)
                self:OnBuffClick(idx)
            end, true, false)
        )
        table.insert(self.selectedbuffitems, bf)
    end
    self.go_selectedbuffitem:SetActive(false)

    self.go_buffitem = self.go_Buff.transform:Find("Buff").gameObject
    self.buffitems = {}
    for i = 1, 4 do
        local go = newObject(self.go_buffitem)
        go.transform:SetParent(self.go_Buff.transform, false)
        go:SetActive(false)
        local bf =
            EventBuffItem:New(
            go,
            i,
            AsyncUI.action(function(idx)
                self:OnBuffClick(idx)
            end, true, false)
        )
        table.insert(self.buffitems, bf)
    end
    self.go_buffitem:SetActive(false)

    self.attrRefesh_L = {}
    self.attrRefesh_R = {}

    for i = 1, 4 do
        local go = transform:Find("content/RefeshDressSuccess/Left/attr" .. i).gameObject
        local ai1 = AttrItemRefesh:New(go, nil)
        table.insert(self.attrRefesh_L, ai1)

        local go2 = transform:Find("content/RefeshDressSuccess/Right/attr" .. i).gameObject
        local ai2 = AttrItemRefesh:New(go2, nil)
        table.insert(self.attrRefesh_R, ai2)
    end

    self.attr_L = {}
    self.attr_R = {}
    for i = 1, 5 do
        local go = transform:Find("content/Up/Left/attr" .. i).gameObject
        local ai1 = AttrItemSimple:New(go)
        table.insert(self.attr_L, ai1)

        local go2 = transform:Find("content/Up/Right/attr" .. i).gameObject
        local ai2 = AttrItemSimple:New(go2)
        table.insert(self.attr_R, ai2)
    end

    self.img_rarity_L = transform:Find("content/Up/Left/rate/Rarity"):GetComponent("Image")
    self.img_rarity_R = transform:Find("content/Up/Right/rate/Rarity"):GetComponent("Image")

    self.img_stars_L = {}
    self.img_stars_R = {}

    self.oldStarRootL = transform:Find("content/Up/Left/rate/oldStar").gameObject
    self.oldStarRootR = transform:Find("content/Up/Right/rate/oldStar").gameObject
    for i = 0, 5 do
        local ai1 = transform:Find("content/Up/Left/rate/oldStar/star (" .. i .. ")"):GetComponent("Image")
        table.insert(self.img_stars_L, ai1)

        local ai2 = transform:Find("content/Up/Right/rate/oldStar/star (" .. i .. ")"):GetComponent("Image")
        table.insert(self.img_stars_R, ai2)
    end

    self.newStarRootL = transform:Find("content/Up/Left/rate/newStar").gameObject
    self.newStarRootR = transform:Find("content/Up/Right/rate/newStar").gameObject

    self.starItemsL = {}
    self.starItemsR = {}
    for i = 1, 4 do
        local starItem = self.newStarRootL.transform:Find("starItem" .. i).gameObject
        table.insert(self.starItemsL, starItem)
        local starItem = self.newStarRootR.transform:Find("starItem" .. i).gameObject
        table.insert(self.starItemsR, starItem)
    end

    self.lv_L = transform:Find("content/Up/Left/lvBg/Lv"):GetComponent("Text")
    self.lv_R = transform:Find("content/Up/Right/lvBg/Lv"):GetComponent("Text")

    self.img_exp_L = transform:Find("content/Up/Left/lvBg/exp/expBg/cover"):GetComponent("Image")
    self.img_exp_R = transform:Find("content/Up/Right/lvBg/exp/expBg/cover"):GetComponent("Image")

    self.go_Up_Lv_L = transform:Find("content/Up/Left/lvBg").gameObject
    self.go_Up_Lv_R = transform:Find("content/Up/Right/lvBg").gameObject

    self.go_Up_Star_L = transform:Find("content/Up/Left/rate").gameObject
    self.go_Up_Star_R = transform:Find("content/Up/Right/rate").gameObject

    self.tr_item1 = transform:Find("content/Sell/Item1")
    self.tr_item2 = transform:Find("content/Sell/Item2")
    self.go_ToRefesh = transform:Find("content/Sell/ToRefesh").gameObject
    self.num1 = transform:Find("content/Sell/Item1/numbg/num"):GetComponent("Text")
    self.num2 = transform:Find("content/Sell/Item2/numbg/num"):GetComponent("Text")
    self.name1 = transform:Find("content/Sell/Item1/content/name"):GetComponent("Text")
    self.name2 = transform:Find("content/Sell/Item2/content/name"):GetComponent("Text")
    self.img_item1 = transform:Find("content/Sell/Item1/content/img"):GetComponent("Image")
    self.img_item2 = transform:Find("content/Sell/Item2/content/img"):GetComponent("Image")
    self.tex_item1 = transform:Find("content/Sell/Item1/content/name"):GetComponent("Text")
    self.tex_item2 = transform:Find("content/Sell/Item2/content/name"):GetComponent("Text")
    self.slider = transform:Find("content/Sell/Slider"):GetComponent("Slider")

    self.num = transform:Find("content/Sell/num"):GetComponent("Text")

    self.JB1 = transform:Find("content/Sell/add"):GetComponent("JButton")
    self.JB1:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnAddClick()
        end, true, false)
    )
    self.JB2 = transform:Find("content/Sell/del"):GetComponent("JButton")
    self.JB2:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnDelClick()
        end, true, false)
    )

    self.go_bot = transform:Find("bot").gameObject
    self.tr_btnGet= transform:Find("bot/getBtn")
    self.tr_btn1 = transform:Find("bot/confirmBtn")
    self.tr_btn2 = transform:Find("bot/cancelBtn")
    self.btn_Get = self.tr_btnGet:GetComponent("JButton")
    self.btn_confirm = self.tr_btn1:GetComponent("JButton")
    self.btn_cancel = self.tr_btn2:GetComponent("JButton")
    self.btn_confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnConfirmClick()
        end, true, false)
    )
    self.btn_cancel:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )


    self.cover = transform:Find("cover"):GetComponent("JButton")
    self.cover:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )

    self.goTextClose = transform:Find("title (1)").gameObject

    self.ChooseBuffIndex = 0
    self.fenjienum = 0

    self.gameObject:SetActive(false)

    self.ChooseBuffAction = nil
    self.FenjieItemAction = nil
    self.UseBaoXiangAction = nil
    self.Action = nil

    return self

end

function PopTalkBoxLayer:Show(b)
    self.gameObject:SetActive(b)
    if b then
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:OnCancelClick()
            end, true, false)
        )
    else
        self.subtitle.text = ""
        if self.coroutine ~= nil then
            coroutine.stop(self.coroutine)
            self.continue = nil
        end
        --删除一个返回键
        DD:DelOneBackBtn()
    end
    enableUICameraBlur(b)
end

function PopTalkBoxLayer:SetButnNum(num)
    if num == 1 then
        self.tr_btnGet.gameObject:SetActive(false)
        self.tr_btn1.gameObject:SetActive(true)
        self.tr_btn2.gameObject:SetActive(false)
        self.tr_btn1.localPosition = Vector3(0, -222.3, 0)
    elseif num == 2 then
        self.tr_btnGet.gameObject:SetActive(false)
        self.tr_btn1.gameObject:SetActive(true)
        self.tr_btn2.gameObject:SetActive(true)
        self.tr_btn1.localPosition = Vector3(197, -222.3, 0)
        self.tr_btn2.localPosition = Vector3(-190, -222.3, 0)
    elseif num == 0 then
        self.tr_btn1.gameObject:SetActive(false)
        self.tr_btn2.gameObject:SetActive(false)
        self.tr_btnGet.gameObject:SetActive(true)
    end
end

function PopTalkBoxLayer:ShowBuff(buff, action)
    self.ChooseBuffIndex = 0
    self.subtitle.text = GetUITransTex(10703)
    self:Show(true)

    self.go_Up:SetActive(false)
    self.go_Buff:SetActive(true)
    self.go_refesh:SetActive(false)
    self.go_refeshCZ:SetActive(false)
    self.go_text:SetActive(false)
    self.go_SelectedBuff:SetActive(false)
    self.go_Fenjie:SetActive(false)
    self.go_GiftBox:SetActive(false)

    self.btn_confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnConfirmClick()
        end, true, false)
    )
    self.btn_cancel:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )
    self.cover:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )
    self:SetButnNum(2)

    self.ChooseBuffAction = action

    for i = 1, #self.buffitems do
        self.buffitems[i].gameObject:SetActive(false)
    end
    local buffs = string.split(buff, "|")
    for i = 1, #buffs do
        self.buffitems[i].gameObject:SetActive(true)
        self.buffitems[i]:SetItem(tonumber(buffs[i]), true)
    end

    self.title.text = GetUITransTex(10419)
end

function PopTalkBoxLayer:OnBuffClick(index)
    self:ClearAllSelect()
    self.ChooseBuffIndex = index
end

function PopTalkBoxLayer:ShowSelectedBuff(buffC)
    self.subtitle.text = GetUITransTex(10703)

    self.ChooseBuffIndex = 0
    self:Show(true)

    self.go_Up:SetActive(false)
    self.go_Buff:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_refeshCZ:SetActive(false)
    self.go_text:SetActive(false)
    self.go_SelectedBuff:SetActive(true)
    self.go_Fenjie:SetActive(false)
    self.go_GiftBox:SetActive(false)

    self.btn_confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            if self.ChooseBuffIndex ~= 0 then
                self:OnConfirmClick()
            else
                self:OnCancelClick()
            end
        end, true, false)
    )
    self.btn_cancel:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )
    self.cover:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )
    self:SetButnNum(1)

    for i = 1, #self.selectedbuffitems do
        self.selectedbuffitems[i].gameObject:SetActive(false)
    end
    local index = 1
    for k, v in pairs(buffC) do
        self.selectedbuffitems[index].gameObject:SetActive(true)
        self.selectedbuffitems[index]:SetItem(k, false)
        self.selectedbuffitems[index]:SetNum(v)
        index = index + 1
    end

    self.title.text = GetUITransTex(10420)
end

function PopTalkBoxLayer:ShowFenjie1(t, item1, item2, costnum, itemNum, action)
    self.tr_item2.gameObject:SetActive(false)
    self.go_ToRefesh:SetActive(false)
    self.tr_item1.localPosition = Vector3(0, 103, 0)

    self:ShowFenjie(t, item1, item2, costnum, itemNum, action)
end

function PopTalkBoxLayer:ShowFenjie2(t, item1, item2, costnum, itemNum, action)
    self.tr_item2.gameObject:SetActive(true)
    self.go_ToRefesh:SetActive(true)
    self.tr_item1.localPosition = Vector3(-214, 103, 0)

    self:ShowFenjie(t, item1, item2, costnum, itemNum, action)
end

function PopTalkBoxLayer:ShowFenjie(t, item1, item2, costnum, itemNum, action)
    self.fenjienum = 1
    self:Show(true)
    self.FenjieItemAction = action

    self.open = false
    self:RefeshFenjieNum()

    self.go_Up:SetActive(false)
    self.go_Buff:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_refeshCZ:SetActive(false)
    self.go_text:SetActive(false)
    self.go_SelectedBuff:SetActive(false)
    self.go_Fenjie:SetActive(true)
    self.go_GiftBox:SetActive(false)

    self.btn_confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnConfirmClick()
        end, true, false)
    )
    self.btn_cancel:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )
    self.cover:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )
    self:SetButnNum(2)

    self.slider.maxValue = itemNum
    self.slider.value = 1
    self.num.text = itemNum
    self.cost = costnum

    self.name1.text = item1.name
    self.name2.text = item2.name

    self.img_item1.sprite = DD.SkillAtlas[item1.icon]
    --self.img_item1.GetComponent<ItemPress>().ItemID = item1.Id;

    self.img_item2.sprite = DD.SkillAtlas[item2.icon]
    --self.img_item2.GetComponent<ItemPress>().ItemID = item2.Id;

    self.title.text = t
end

function PopTalkBoxLayer:ShowGiftBox(type, ID, action)
    self.ChooseBuffIndex = 0
    self:Show(true)

    self.go_Up:SetActive(false)
    self.go_Buff:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_refeshCZ:SetActive(false)
    self.go_text:SetActive(false)
    self.go_SelectedBuff:SetActive(false)
    self.go_Fenjie:SetActive(false)
    self.go_GiftBox:SetActive(true)

    self.UseBaoXiangAction = action

    --清空附件
    for i = 1, #self.popitems do
        self.popitems[i].gameObject:SetActive(false)
    end

    --[[

    --礼装
    if data.dress~= nil then
        for i=1,#data.dress do 
            if maxNum==5  then
                break;
            end
            local dress=data.dress[i];
            for i=1,#self.popitems do 
                local it=self.popitems[i];
                if (not it.gameObject.activeSelf) and it.type==3 then
                    maxNum=maxNum+1;
                    it.gameObject:SetActive(true);
                    it:SetItem(dress);
                    break;
                end
            end
            --print(dress.did.."  "..dress.lv);
        end
    end

]]
    if type == 1 then
        local questJo = QuestJODic.instance():getCfgWithId(ID)

        local maxNum = 0

        for i = 1, #questJo.Rewards do
            if maxNum == 5 then
                break
            end
            for j = 1, #self.popitems do
                local it = self.popitems[j]
                if (not it.gameObject.activeSelf) and it.type == 1 then
                    maxNum = maxNum + 1
                    it.gameObject:SetActive(true)
                    it:SetItem(questJo.Rewards[i].id, questJo.Rewards[i].count)
                    break
                end
            end
        end

        self.btn_confirm:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnConfirmClick()
            end, true, false)
        )
        self.btn_cancel:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnCancelClick()
            end, true, false)
        )
        self.cover:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnCancelClick()
            end, true, false)
        )
        self:SetButnNum(1)
        self.title.text = GetUITransTex(10515)
    elseif type == 3 then
        --[[
        var PJ = AssetMgr.PurchaseDic[ID];
        var itemlist = PJ.Items;
        for (int i = 0; i < itemlist.Count; i++)
        {
            BagItem psi = items[i].GetComponent<BagItem>();
            if (psi != null && !psi.gameObject.activeSelf)
            {

                items[i].gameObject:SetActive(true);
                items[i]:setUpItem(itemlist[i], 0, false);
            }
        }
        ]]
        self.btn_confirm:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnConfirmClick()
            end, true, false)
        )
        self.btn_cancel:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnCancelClick()
            end, true, false)
        )
        self.cover:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnCancelClick()
            end, true, false)
        )
        self:SetButnNum(1)
        self.title.text = GetUITransTex(10143)
    elseif type == 5 then
        local maxNum = 0
        local item = ItemDic.instance():getItemCfgWithId(ID)
        local itemlist = item.Inners
        for i = 1, #itemlist do
            if maxNum == 5 then
                break
            end
            for j = 1, #self.popitems do
                local it = self.popitems[j]
                if (not it.gameObject.activeSelf) and it.type == 1 then
                    maxNum = maxNum + 1
                    it.gameObject:SetActive(true)
                    it:SetItem(itemlist[maxNum].id, itemlist[maxNum].count)
                    break
                end
            end
        end

        local dresslist = item.Dressin
        for i = 1, #dresslist do
            if maxNum == 5 then
                break
            end
            for j = 1, #self.popitems do
                local it = self.popitems[j]
                if (not it.gameObject.activeSelf) and it.type == 3 then
                    maxNum = maxNum + 1
                    it.gameObject:SetActive(true)
                    local d = {}
                    d.did = dresslist[maxNum].id
                    d.lv = 1
                    d.star = 1
                    it:SetItem(d)
                    break
                end
            end
        end

        self.btn_confirm:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnConfirmClick()
            end, true, false)
        )
        self.btn_cancel:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnCancelClick()
            end, true, false)
        )
        self.cover:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnCancelClick()
            end, true, false)
        )
        self:SetButnNum(2)
        self.title.text = GetUITransTex(10143)
    end
end

function PopTalkBoxLayer:ShowItems(items,type,onclick)
    self.ChooseBuffIndex = 0
    self:Show(true)

    if type==1 then
        self:SetButnNum(0)
        self.btn_Get:SetOnClickLuaCallback(
            AsyncUI.action(function()
                if onclick~= nil then
                    self:Hide()
                    onclick();
                end
            end, true, false)
        )
    else
        self:SetButnNum(1)
    end

    self.go_Up:SetActive(false)
    self.go_Buff:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_refeshCZ:SetActive(false)
    self.go_text:SetActive(false)
    self.go_SelectedBuff:SetActive(false)
    self.go_Fenjie:SetActive(false)
    self.go_GiftBox:SetActive(true)

    --清空附件
    for i = 1, #self.popitems do
        self.popitems[i].gameObject:SetActive(false)
    end

    local maxNum = 0
    for i = 1, #items do
        if maxNum == 5 then
            break
        end
        for j = 1, #self.popitems do
            local it = self.popitems[j]
            if (not it.gameObject.activeSelf) and it.type == 1 then
                maxNum = maxNum + 1
                it.gameObject:SetActive(true)
                it:SetItem(items[i].id, items[i].count)
                break
            end
        end
    end

    self.title.text = GetUITransTex(10515)

    self.btn_confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:Hide()
        end, true, false)
    )
end

function PopTalkBoxLayer:SetLCZ(b1, DInfo)
    local aff = DressConfig.instance():getAffixById(DInfo.affix)
    self.BDitem1:SetBd(1, aff.skill, 0, DInfo.affix%2 == 0)
end

function PopTalkBoxLayer:SetRCZ(b1, DInfo)
    local aff = DressConfig.instance():getAffixById(DInfo.affix)
    self.BDitem2:SetBd(1, aff.skill, 0, DInfo.affix%2 == 0)
end

function PopTalkBoxLayer:OnAddClick()
    if self.slider.value ~= tonumber(self.num.text) then
        --self.num1.text = (tonumber(self.num1.text) + 1)
        --self.num2.text = ((tonumber(self.num1.text) + 1) * self.cost)
        self.slider.value = self.slider.value + 1
    end
end

function PopTalkBoxLayer:OnDelClick()
    if self.slider.value ~= 0 then
        --self.num1.text = (tonumber(self.num1.text) - 1)
        --self.num2.text = ((tonumber(self.num1.text) - 1) * self.cost)
        self.slider.value = self.slider.value - 1
    end
end

function PopTalkBoxLayer:ClearAllSelect()
    for i = 1, #self.buffitems do
        self.buffitems[i]:MakeSelect(false)
    end
end

function PopTalkBoxLayer:ShowContentWithIdAndItemifno(msgId, num, name, action)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    if msg ~= nil then
        local content = clone(msg.text)
        content = string.gsub(content, "{0}", name)
        content = string.gsub(content, "{1}", num)
        self:ShowContentTex(msg.title, content, action)
    else
        self:ShowContentTex("", msgId, action)
    end
end
function PopTalkBoxLayer:ShowContentWithIdAndItemifno4(msgId, num1, name1, num2, name2, action)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    if msg ~= nil then
        local content = clone(msg.text)
        content = string.gsub(content, "{0}", num1 or "")
        content = string.gsub(content, "{1}", name1 or "")
        content = string.gsub(content, "{2}", num2 or "")
        content = string.gsub(content, "{3}", name2 or "")
        self:ShowContentTex(msg.title, content, action)
    else
        self:ShowContentTex("", msgId, action)
    end
end

function PopTalkBoxLayer:ShowContent(msgId, action)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    if msg then
        self:ShowContentTex(msg.title, msg.text, action)
    else
        self:ShowContentTex("", msgId, action)
    end
end

function PopTalkBoxLayer:ShowContentWithName(msgId,name,action)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    if msg ~= nil then
        local content = clone(msg.text)
        content = string.gsub(content, "{0}", name or "")
        self:ShowContentTex(msg.title, content, action)
    else
        self:ShowContentTex("", msgId, action)
    end
end

function PopTalkBoxLayer:ShowContentCharStar(msgId, num, name, action)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    local content = clone(msg.text)
    content = string.gsub(content, "{0}", num)
    content = string.gsub(content, "{1}", name)

    self:ShowContentTex(msg.title, content, action)
end

function PopTalkBoxLayer:ShowContentWc(msgId, action, noaction, coverAction)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    self:ShowContentTex(msg.title, msg.text, action, noaction, coverAction)
end

function PopTalkBoxLayer:ShowContentTex(t, c, action, oncancel, coverAction)
    --EasyTouch.SetEnabled(false);
    self:SetButnNum(2)
    self.desc.text = c
    self.title.text = t
    self.Action = action
    self.CancelAction = oncancel

    self.btn_confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnConfirmClick()
        end, true, false)
    )
    self.btn_cancel:SetOnClickLuaCallback(
        AsyncUI.action(function()
            if oncancel ~= nil then
                self:Hide()
                oncancel()
                self.Action = nil
                self.CancelAction = nil
                self.FenjieItemAction = nil
                self.ChooseBuffAction = nil
                self.UseBaoXiangAction = nil
                self.showClose = true
                self:StopRefeshFenjieNum()
                return
            end
            self:OnCancelClick()
        end, true, false)
    )
    self.cover:SetOnClickLuaCallback(
        AsyncUI.action(function()
            if coverAction ~= nil and type(coverAction) == "function" then
                self:Hide()
                coverAction()
                self.Action = nil
                self.CancelAction = nil
                self.FenjieItemAction = nil
                self.ChooseBuffAction = nil
                self.UseBaoXiangAction = nil
                self.showClose = true
                self:StopRefeshFenjieNum()
                return
            end
            self:OnCancelClick()
        end, true, false)
    )

    self:Show(true)
    self.go_Up:SetActive(false)
    self.go_Buff:SetActive(false)
    self.go_SelectedBuff:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_refeshCZ:SetActive(false)
    self.go_text:SetActive(true)
    self.desc.gameObject:SetActive(true)
    self.go_Fenjie:SetActive(false)
    self.go_GiftBox:SetActive(false)
end

function PopTalkBoxLayer:ShowContentNoCancel(msgId, action)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    self:ShowContentNoCancelTex(msg.title, msg.text, action)
end

function PopTalkBoxLayer:ShowContentNoCancelTex(t, c, action)
    --EasyTouch.SetEnabled(false);
    self:SetButnNum(1)

    self.desc.text = c
    self.title.text = t

    self.Action = action

    self.btn_confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnConfirmClick()
        end, true, false)
    )
    self.btn_cancel:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )
    self.cover:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnConfirmClick()
        end, true, false)
    )

    self:Show(true)
    self.go_Up:SetActive(false)
    self.go_Buff:SetActive(false)
    self.go_SelectedBuff:SetActive(false)
    self.go_refesh:SetActive(false)
    self.go_refeshCZ:SetActive(false)
    self.go_text:SetActive(true)
    self.desc.gameObject:SetActive(true)
    self.go_Fenjie:SetActive(false)
    self.go_GiftBox:SetActive(false)
end

function PopTalkBoxLayer:SetRefeshL(aiRefesh)
    for i = 1, #self.attrRefesh_L do
        self.attrRefesh_L[i]:SetRefesh(aiRefesh[i])
    end
end

function PopTalkBoxLayer:SetRefeshR(aiRefesh)
    for i = 1, #self.attrRefesh_R do
        self.attrRefesh_R[i]:SetRefesh(aiRefesh[i])
        self.attrRefesh_R[i]:SetUp(self.attrRefesh_L[i].Num)
    end
end

function PopTalkBoxLayer:SetAttrL(ai)
    for i = 1, #ai do
        self.attr_L[i]:CopyAttr(ai[i])
    end
end

function PopTalkBoxLayer:SetAttrR(ai)
    for i = 1, #ai do
        self.attr_R[i]:CopyAttr(ai[i])
        self.attr_R[i]:SetUp(self.attr_L[i].Num)
    end
end

function PopTalkBoxLayer:SetAttrByHeroL(hero)
    local strs = {"atk", "def1", "def2", "luk", "hp"}
    for i = 1, 5 do
        self.attr_L[i]:SetAttr(strs[i], hero:CalcHeroProp(strs[i]))
    end
end

function PopTalkBoxLayer:SetAttrByHeroR(hero)
    local strs = {"atk", "def1", "def2", "luk", "hp"}
    for i = 1, 5 do
        self.attr_R[i]:SetAttr(strs[i], hero:CalcHeroProp(strs[i]))
        self.attr_R[i]:SetUp(self.attr_L[i].Num)
    end
end

function PopTalkBoxLayer:SetLvL(lv)
    self.lv_L.text = "LV " .. lv
end
function PopTalkBoxLayer:SetLvR(lv)
    self.lv_R.text = "LV " .. lv
end

function PopTalkBoxLayer:SetExpL(per)
    self.img_exp_L.fillAmount = per
end
function PopTalkBoxLayer:SetExpR(per)
    self.img_exp_R.fillAmount = per
end

function PopTalkBoxLayer:SetStarL(star, isDress)

    self.newStarRootL:SetActive(false)
    self.oldStarRootL:SetActive(true)
    for i = 1, star do
        self.img_stars_L[i].sprite = DD.Atlas["star2"]
    end
    for i = star + 1, 6 do
        self.img_stars_L[i].sprite = DD.Atlas["star1"]
    end

end
function PopTalkBoxLayer:SetStarR(star, isDress)
    self.newStarRootR:SetActive(false)
    self.oldStarRootR:SetActive(true)
    for i = 1, star do
        self.img_stars_R[i].sprite = DD.Atlas["star2"]
    end
    for i = star + 1, 6 do
        self.img_stars_R[i].sprite = DD.Atlas["star1"]
    end
end

function PopTalkBoxLayer:newSetStar(star, str)
    for k, v in pairs(self["starItems" .. str]) do
        v:SetActive(false)
    end
    local cfg = StarUpConfig.instance():getCfgById(star)
    local subStarCount = StarUpConfig.instance():getStarSubCount(cfg.star)
    local subStar = cfg.sub_star
    for i = 1, subStarCount do
        local go = self["starItems" .. str][i]
        go:SetActive(true)
        local img = go.transform:Find("img"):GetComponent("Image")
        if i <= subStar then
            img.sprite = DD.SkillAtlas["star" .. cfg.star .. "_1"]
        else
            img.sprite = DD.SkillAtlas["star" .. cfg.star .. "_0"]
        end
        img:SetNativeSize()
    end
end

function PopTalkBoxLayer:SetRarity(sp)
    self.img_rarity_L.sprite = sp
    self.img_rarity_R.sprite = sp
end

--function PopTalkBoxLayer:ShowContentTitle( msgID,  type = 0,  action = null,  isHero = true)
function PopTalkBoxLayer:ShowContentTitle(msgID, type, action, isHero)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgID)
    self:ShowContentTitleTex(msg.title, type, action, isHero)
end

function PopTalkBoxLayer:ShowContentTitleWithCancel(msgId, type, action, cancelAction, isHero, showClose)
    local msg = MsgboxDic.instance():getItemCfgWithId(msgId)
    self.CancelAction = cancelAction
    self.showClose = showClose
    self:ShowContentTitleTex(msg.title, type, action, isHero)
end

--function PopTalkBoxLayer:ShowContentTitle( t, type=0,  action = null, isHero=true)
function PopTalkBoxLayer:ShowContentTitleTex(t, type, action, isHero)
    --EasyTouch.SetEnabled(false);
    self.go_Buff:SetActive(false)
    self.go_SelectedBuff:SetActive(false)

    self.desc.gameObject:SetActive(false)

    self.Action = action

    self:Show(true)

    self.attr_L[5].gameObject:SetActive(isHero)
    self.attr_R[5].gameObject:SetActive(isHero)

    self.btn_confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnConfirmClick()
        end, true, false)
    )
    self.btn_cancel:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnCancelClick()
        end, true, false)
    )

    if self.showClose then
        self.cover:SetOnClickLuaCallback(
            AsyncUI.action(function()
                self:OnConfirmClick()
            end, true, false)
        )
        self.goTextClose:SetActive(true)
    else
        self.cover:SetOnClickLuaCallback(
            AsyncUI.action(function()
            end, true, false)
        )
        self.goTextClose:SetActive(false)
    end

    self:SetButnNum(1)

    if type == 1 then
        --刷新
        self.go_Up:SetActive(false)
        self.go_refesh:SetActive(true)
        self.go_refeshCZ:SetActive(false)
        self.go_text:SetActive(false)
        self.go_Fenjie:SetActive(false)
        self.go_GiftBox:SetActive(false)
        self:SetButnNum(2)
    elseif type == 2 then
        --升级
        self.go_Up:SetActive(true)
        self.go_refesh:SetActive(false)
        self.go_refeshCZ:SetActive(false)
        self.go_text:SetActive(false)
        self.go_Fenjie:SetActive(false)
        self.go_GiftBox:SetActive(false)

        self.go_Up_Lv_L:SetActive(true)
        self.go_Up_Lv_R:SetActive(true)
        self.go_Up_Star_L:SetActive(false)
        self.go_Up_Star_R:SetActive(false)
    elseif type == 3 then
        --升星
        self.go_Up:SetActive(true)
        self.go_refesh:SetActive(false)
        self.go_refeshCZ:SetActive(false)
        self.go_text:SetActive(false)
        self.go_Fenjie:SetActive(false)
        self.go_GiftBox:SetActive(false)

        self.go_Up_Lv_L:SetActive(false)
        self.go_Up_Lv_R:SetActive(false)
        self.go_Up_Star_L:SetActive(true)
        self.go_Up_Star_R:SetActive(true)

        self.goTextClose:SetActive(false)
    elseif type == 4 then
        --词缀
        self.go_Up:SetActive(false)
        self.go_refesh:SetActive(false)
        self.go_refeshCZ:SetActive(true)
        self.go_text:SetActive(false)
        self.go_Fenjie:SetActive(false)
        self.go_GiftBox:SetActive(false)

        self.go_Up_Lv_L:SetActive(false)
        self.go_Up_Lv_R:SetActive(false)
        self.go_Up_Star_L:SetActive(false)
        self.go_Up_Star_R:SetActive(false)
        self:SetButnNum(2)
    end

    self.title.text = t
end

function PopTalkBoxLayer:Hide()
    --EasyTouch.SetEnabled(true);
    self:Show(false)
    for i = 1, #self.buffitems do
        self.buffitems[i].gameObject:SetActive(false)
    end
end

function PopTalkBoxLayer:OnCancelRefeshClick()
    self.Action = nil
    self.showClose = true
    self:Hide()
end

function PopTalkBoxLayer:OnConfirmClick()
    self.showClose = true
    if self.ChooseBuffAction ~= nil then
        if self.ChooseBuffIndex > 0 then
            self:Hide()
            self.ChooseBuffAction()
            self.ChooseBuffAction = nil
        else
            self.ChooseBuffAction = nil
            PopBox:ShowPopID(20017)
            self:OnConfirmClick()
        end

        do
            return
        end
    end
    if self.FenjieItemAction ~= nil then
        if self.fenjienum > 0 then
            self:Hide()
            self.FenjieItemAction(self.fenjienum)
            self.FenjieItemAction = nil
        else
            self.FenjieItemAction = nil
            PopBox:ShowPopID(20096)
        end

        do
            return
        end
    end
    if self.UseBaoXiangAction ~= nil then
        self.UseBaoXiangAction()
        self.UseBaoXiangAction = nil
        self:Hide()

        do
            return
        end
    end
    if self.Action ~= nil then
        self:Hide()
        self.Action()
        self.Action = nil

        do
            return
        end
    end

    self:Hide()
    self:StopRefeshFenjieNum()
end

function PopTalkBoxLayer:OnCancelClick()
    self:Hide()
    if self.CancelAction ~= nil then
        self.CancelAction()
        self.CancelAction = nil
    end
    self.Action = nil
    self.FenjieItemAction = nil
    self.ChooseBuffAction = nil
    self.UseBaoXiangAction = nil
    self.showClose = true
    self:StopRefeshFenjieNum()
end

function PopTalkBoxLayer:RefeshFenjieNum()
    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.continue = nil
    end
    self.continue =
        coroutine.start(
        AsyncUI.action(function()
            while self.open == false do
                if not AsyncUI.wait(0.1) then return end
                self.num1.text = math.floor(self.slider.value)
                self.num2.text = math.floor(self.slider.value) * self.cost
                self.fenjienum = math.floor(self.slider.value)
            end
        end, true, false),
        self.transform
    )
end

function PopTalkBoxLayer:StopRefeshFenjieNum()
    self.open = true
    if self.coroutine ~= nil then
        coroutine.stop(self.coroutine)
        self.continue = nil
    end
end

AsyncUI.install(PopTalkBoxLayer, "ControllerLayer.TwoStageBox.PopTalkBoxLayer", 3, true)
return PopTalkBoxLayer
