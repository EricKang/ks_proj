local AsyncUI = require("Utils.AsyncUI")
local DressSelectControllerLayer = {
}
DressSelectControllerLayer.__index = DressSelectControllerLayer;

local LuaResManager = require("Utils.LuaResManager");
local DressItem = import (".DressSelect.DressItem");
local DressConfig = import("Config.DressConfig")
local UIDropDown = import("ControllerLayer.TwoStageBox.SortScreen.UIDropDown")

function DressSelectControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, DressSelectControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = DressSelectControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.DressSelectControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function DressSelectControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/DressSelect/DressSelectController"
    }, oncomplete)
end

function DressSelectControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished;
    self.onAllfinish = onAllfinish;

    LuaResManager:loadRes("DressSelect",'DressSelectController'  ,AsyncUI.action(function ( _prefab )
        local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        -- copyBlackBorder(self.transform);
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
    end, true, false));

    self.confirmBtn = self.transform:Find("bg/confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnConfirmClick()
    end, true, false));

    self.teamListCloseBtn = self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnBackClick()
    end, true, false));

    self.dressItems = {};
    self.dressItemsshow = {};
    self.tr_dressRoot = self.transform:Find("bg/Dress/Mask/List");
    self.go_dressItem = self.tr_dressRoot:Find("DressItem").gameObject;
    for i = 1,5 do
    
        local go = newObject(self.go_dressItem);
        go.transform:SetParent(self.tr_dressRoot, false);
        go:SetActive(false);

        local tb = DressItem:New(go,AsyncUI.action(function (dress)
            -- body
            self:ClickDressBtn(dress);
        end, true, false));
        table.insert( self.dressItems, tb);
    end
    self.go_dressItem:SetActive(false);
    self.go_dressItem.transform:SetAsLastSibling();



    self.dressDropDown = UIDropDown:New(self.transform:Find("bg/DressDropDown"), {GetUITransTex(10046), GetUITransTex(10047), GetUITransTex(10050), GetUITransTex(10049)})
    self.dressDropDown:Init(
        AsyncUI.action(function(index)
            

            self:LoadSameNameDress(self.starUpDress, self.DInfo, index)
        end, true, false)
    )

    self.tr_TeamList = self.transform:Find("bg"):GetComponent("RectTransform");

    self.continue=nil;

    self:Show(true);

    return self

end


function DressSelectControllerLayer:Show(bool)
    
    if bool then
        self.gameObject:SetActive(bool);
        self.tr_TeamList:DOAnchorPosX(-413, 0.1);
    end
    if not(bool) then
        self.tr_TeamList:DOAnchorPosX(-1370, 0.1):OnComplete(AsyncUI.action(function (  )
            -- body
            if self.coroutine~= nil then
                coroutine.stop(self.coroutine)
                self.coroutine= nil
            end
            self.gameObject:SetActive(bool);
            destroy(self.gameObject);
            self:onfinished();
        end, true, false)
        );
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:OnBackClick()
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--加载同名礼装
function DressSelectControllerLayer:LoadSameNameDress(sud,DInfo,by)
    if by == nil then
        by = 1
    end
    self.starUpDress = sud;
    self.DInfo = DInfo

    for i, v in ipairs(self.dressItemsshow) do
        v.gameObject:SetActive(false)
    end

    table.Clear(self.dressItemsshow);
    self.dressList = {}

    self:setDressList()
    self:SortAllDress(by);
    
    for i,v in ipairs(self.dressList) do
        local tb = self:GetDressItem(i);
        -- tb:SetItem(v);
        -- tb:CheckState();
        table.insert( self.dressItemsshow, tb);
    end

    self:RefeshDressAsyn()
end

function DressSelectControllerLayer:setDressList()
    table.Clear(self.dressList)
    local DressList = GBIns:getDressList();
    for k,v in pairs(DressList) do
        --排除自己和所有已经选择的(包含狗粮)
        -- if self.DInfo.id ~= v.id and not (self.starUpDress:IsHaveItem() and self.starUpDress.DInfo.id == v.id) then
        if self.DInfo.id ~= v.id and (not (self.starUpDress:IsHaveItem() and self.starUpDress.DInfo.id == v.id)) and (v.did == self.DInfo.did or DressConfig.instance():getDressById(v.did).p1_type == 5) and v.isLock == 0 then
            table.insert(self.dressList, v)
        end
    end
end


function DressSelectControllerLayer:RefeshDressAsyn()
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine= nil
    end
    self.coroutine=coroutine.start(
        AsyncUI.action(function()
            for i, v in ipairs (self.dressList) do
                -- self.tr_dressRoot.transform:GetChild(i-1).gameObject:SetActive(true);
                self.dressItemsshow[i].gameObject:SetActive(true)
                self.dressItemsshow[i]:SetItem(v)
                --self.dressItemsshow[i]:CheckState()
                if not AsyncUI.wait(0.005) then return end
            end

        end, true, false), self.transform
    )
end

function DressSelectControllerLayer:GetDressItem(index)
    
    for i = index,#self.dressItems do
    
        if not self.dressItems[i].gameObject.activeSelf then
        
            self.dressItems[i].gameObject:SetActive(false);
            return self.dressItems[i]
        end
    end

    local go = newObject(self.go_dressItem);
    go.transform:SetParent(self.tr_dressRoot, false);
    go:SetActive(false);

    local tb = DressItem:New(go,AsyncUI.action(function (dress)
        self:ClickDressBtn(dress);
    end, true, false));
    table.insert( self.dressItems, tb);
    self.go_dressItem:SetActive(false);
    self.go_dressItem.transform:SetAsLastSibling();

    return tb

end

function DressSelectControllerLayer:ClickDressBtn(dress)

    if dress:IsEquip() then
    
        PopTalkBox:ShowContent(10021,AsyncUI.action(function (  )
            -- body
            self:AfterStartUpClick(dress);
        end, true, false) );
    
    else
    
        self:AfterStartUpClick(dress);
    end
end


function DressSelectControllerLayer:SortAllDress(by)
    if by == 1 then
        table.sort(self.dressList, AsyncUI.action(function(a, b)
            local valA = 200
            if a.did == self.DInfo.did then
                valA = 0
            end

            local valB = 200 
            if b.did == self.DInfo.did then
                valB = 0
            end

            return valA < valB
        end, true, false))
    else
        self.dressList = SortScreenBox:sortDress(self.dressList, nil ,by)
    end
end

function DressSelectControllerLayer:AfterStartUpClick(dress)
    self.starUpDress:SetDress(dress.Dress);
    self:CloseHeroAndDress();
    self:Show(false);
end

function DressSelectControllerLayer:CloseHeroAndDress()
    for i = 1,#self.dressItems do
    
        self.dressItems[i].gameObject:SetActive(false);
        self.dressItems[i].isUsed = false;
        
    end
end

function DressSelectControllerLayer:OnConfirmClick()
    self:CloseHeroAndDress();
    self:Show(false);

end

function DressSelectControllerLayer:OnBackClick()
    self:CloseHeroAndDress();
    self:Show(false);

end


AsyncUI.install(DressSelectControllerLayer, "ControllerLayer.DressSelectControllerLayer", 4, true)
return DressSelectControllerLayer