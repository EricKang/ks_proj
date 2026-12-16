local AsyncUI = require("Utils.AsyncUI")
local PopRewardBoxLayer = {
    isInited = false
}

PopRewardBoxLayer.__index = PopRewardBoxLayer

local LuaResManager = require("Utils.LuaResManager")
local PopItem = import("..PopItem.PopItem")
local PopStone = import("..PopItem.PopStone")
local PopHero = import("..PopItem.PopHero")
local PopDress = import("..PopItem.PopDress")

local ObjectPool = import("Utils.ObjectPool")
local NewCharController = import(".NewCharController")
local ItemDic = require "Config.ItemDic"

PopRewardBox = nil

function PopRewardBoxLayer.instance()
    if PopRewardBoxLayer.__instance == nil then
        PopRewardBoxLayer.__instance = PopRewardBoxLayer:New(GameObject.Find("GB/GBCVS").transform, nil)
        PopRewardBox = PopRewardBoxLayer.__instance
    end

    return PopRewardBoxLayer.__instance
end

function PopRewardBoxLayer:New(parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, PopRewardBoxLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = PopRewardBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.PopRewardBoxLayer", AsyncUI.pack(parentTransform, onfinished), onloadcomplete)
end

function PopRewardBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/PopRewardBox"
    }, oncomplete)
end

function PopRewardBoxLayer:afterpreload(parentTransform, onfinished)
    if self.isInited then
        return
    end
    self.isInited = true



    self.onfinished = onfinished

    LuaResManager:loadRes(
        "TwoStage",
        "PopRewardBox",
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

    self.anim = self.transform:GetComponent("Animator")
    self.tex_t = self.transform:Find("t"):GetComponent("Text")

    self.confirm =self.transform:GetComponent("JButton");
    self.confirm:SetOnClickLuaCallback(
        AsyncUI.action(function()
            self.confirm.enabled=false;
            self:OnCloseClick()
        end, true, false)
    )


    self.getBtn = self.transform:Find("getBtn").gameObject
    self.getBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.onGetClick))

    self.cancelBtn = self.transform:Find("cancelBtn").gameObject
    self.cancelBtn:GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.OnCloseClick))

    self.title = self.transform:Find("title").gameObject

    self.tr_itemRoot = self.transform:Find("items")
    self.tr_ScrollContent = self.transform:Find("SC/Viewport/scroll")
    self.go_item = self.tr_itemRoot:Find("PopItem").gameObject
    self.go_item:SetActive(false)

    self.go_hero = self.tr_itemRoot:Find("PopHero").gameObject
    self.go_hero:SetActive(false)

    self.go_dress = self.tr_itemRoot:Find("PopDress").gameObject
    self.go_dress:SetActive(false)

    self.go_stone = self.tr_itemRoot:Find("PopStone").gameObject
    self.go_stone:SetActive(false)

    self.itemPool = ObjectPool:New(self.go_item, 20, self.tr_itemRoot, 5)
    self.heroPool = ObjectPool:New(self.go_hero, 10, self.tr_itemRoot, 1)
    self.dressPool = ObjectPool:New(self.go_dress, 10, self.tr_itemRoot, 5)
    self.stonePool = ObjectPool:New(self.go_stone, 10, self.tr_itemRoot, 1)

    self.popitems = {}

    self.gameObject:SetActive(false)

    return self

end

function PopRewardBoxLayer:OnCloseClick()
    self.anim:SetInteger("state", 2)

    if self.tw ~= nil then
        self.tw:Kill()
    end

    self.tw =
        self.transform:DOScaleZ(1, 0):SetDelay(0.2):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:Show(false)
                self:AfterPlay()
            end, true, false)
        )
    )
end

function PopRewardBoxLayer:AfterPlay()
    if self.popHeroList ~= nil then
        self:PopHero()
    else
        if self.onend ~= nil then
            self.onend() --执行显示后续操作
        end
    end
end

function PopRewardBoxLayer:onGetClick( )
    if self.onGet ~= nil then
        self.onGet()

        self.onGet = nil
    end

    self:Show(false)
    if self.tw ~= nil then
        self.tw:Kill()
    end
end

function PopRewardBoxLayer:ShowRewards(data, onget)

    self.onGet = onget

    self:ShowPopItems(data)

    self.getBtn:SetActive(true)
    self.cancelBtn:SetActive(true)
    self.title:SetActive(false)
    self.tex_t.gameObject:SetActive(false)
end

function PopRewardBoxLayer:ShowPopItems(data, onend, title)

    self.onend = onend

    self.getBtn:SetActive(false)
    self.cancelBtn:SetActive(false)
    self.title:SetActive(true)
    self.tex_t.gameObject:SetActive(true)
    if title then
        self.tex_t.text = title
    else
        self.tex_t.text = GetUITransTex(10056)
    end


    --剔除皮肤道具

    local maxNum = 0
    if data.items ~= nil then
        for k, v in pairs(data.items) do
            local itemJO = ItemDic.instance():getItemCfgWithId(k);
            if itemJO~=nil and itemJO.id ~= 61 and itemJO.id ~= 304 and itemJO.id ~= 303  and itemJO.id ~= 62 and itemJO.type~=20 and tonumber(v) > 0 then
                maxNum = maxNum + 1
            end
        end
    end

    --剔除皮肤道具

    if data.rewards ~= nil then
        for k, v in pairs(data.rewards) do
            local itemJO = ItemDic.instance():getItemCfgWithId(k);
            if itemJO~=nil and itemJO.id ~= 61 and itemJO.id ~= 304 and itemJO.id ~= 303  and itemJO.id ~= 62 and itemJO.type~=20 and tonumber(v) > 0 then
                maxNum = maxNum + 1
            end
        end
    end

    if data.dress ~= nil then
        maxNum = maxNum + #data.dress
    end



    local itemRoot = self.tr_itemRoot
    if maxNum > 8 then
        itemRoot = self.tr_ScrollContent
    end
    --物品
    if data.items ~= nil then
        for k, v in pairs(data.items) do
            local itemJO = ItemDic.instance():getItemCfgWithId(k);
            if  itemJO~=nil and itemJO.id ~= 61 and itemJO.id ~= 304 and itemJO.id ~= 303 and itemJO.id ~= 62 and itemJO.type~=20 and tonumber(v) > 0 then
                local go = self.itemPool:Get()
                go.transform:SetParent(itemRoot)
                go.transform.localScale = Vector3(1, 1, 1)
                go.transform.localPosition = Vector3(0, 0, 0)
                local psi = PopItem:New(go.transform)
                psi:SetItem(k, v)
            end
        end
    end

    --物品
    if data.rewards ~= nil then
        for k, v in pairs(data.rewards) do
            local itemJO = ItemDic.instance():getItemCfgWithId(k);
            if  itemJO~=nil and itemJO.id ~= 61 and itemJO.id ~= 304 and itemJO.id ~= 303 and itemJO.id ~= 62 and itemJO.type~=20 and tonumber(v) > 0 then
                local go = self.itemPool:Get()
                go.transform:SetParent(itemRoot)
                go.transform.localScale = Vector3(1, 1, 1)
                go.transform.localPosition = Vector3(0, 0, 0)
                local psi = PopItem:New(go.transform)
                psi:SetItem(k, v)
            end
        end
    end

    --礼装
    if data.dress ~= nil then
        for k, dress in pairs(data.dress) do
            local go = self.dressPool:Get()
            go.transform:SetParent(itemRoot)
            go.transform.localScale = Vector3(0.916, 0.916, 1)
            go.transform.localPosition = Vector3(0, 0, 0)
            local psi = PopDress:New(go.transform)
            psi:SetItem(dress)
        end
    end


    
    self.popHeroList = nil

    --角色
    if data.heros ~= nil then
        if #data.heros > 0 then
            self.popHeroList = {}
            for i = 1, #data.heros do
                table.insert(self.popHeroList, data.heros[i].hid)
            end
        end
    end

    --皮肤
    if data.items ~= nil then
        for k, v in pairs(data.items) do
            local itemJO = ItemDic.instance():getItemCfgWithId(k);
            if  itemJO~=nil and itemJO.type==20 then      
                if  self.popHeroList==nil then
                    self.popHeroList={}
                end
                table.insert(self.popHeroList, itemJO.value)
            end
        end
    end
    if data.rewards ~= nil then
        for k, v in pairs(data.rewards) do
            local itemJO = ItemDic.instance():getItemCfgWithId(k);
            if  itemJO~=nil and itemJO.type==20 then
                if  self.popHeroList==nil then
                    self.popHeroList={}
                end
                table.insert(self.popHeroList, itemJO.value)
            end
        end
    end

    if self.popHeroList~= nil  then
        if maxNum == 0 then
            self:AfterPlay()
            return
        end
    else
        if maxNum == 0 then
            self:AfterPlay()
            return
        end
    end





    self:Show(true)
    self.anim:SetInteger("state", 1)

    --onend
end

function PopRewardBoxLayer:PopHero()
    return AsyncUI.run(function()

    local heros=self.popHeroList;

    local charInfo22 =
        AsyncUI.new(NewCharController, getRootPos(), AsyncUI.action(function()
            --完成回调
            if self.onend ~= nil then
                self.onend() --执行显示后续操作
            end
        end, true, false), AsyncUI.action(function()
            --跳过回调
            if self.onend ~= nil then
                self.onend() --执行显示后续操作
            end
        end, true, false))
    charInfo22:ShowList(heros)

    end)
end

function PopRewardBoxLayer:Show(b)

    if ((not self.gameObject.activeSelf) and b) or (not b) then
        enableUICameraBlur(b)
    end

    self.gameObject:SetActive(b)

    if b then
        self.confirm.enabled=true;
        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:OnCloseClick()
            end, true, false)
        )
    else
        self.itemPool:RecycleAll()
        self.dressPool:RecycleAll()
        self.heroPool:RecycleAll()
        self.stonePool:RecycleAll()
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end


AsyncUI.install(PopRewardBoxLayer, "ControllerLayer.TwoStageBox.PopRewardBoxLayer", 3, true)
return PopRewardBoxLayer
