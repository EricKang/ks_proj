local AsyncUI = require("Utils.AsyncUI")
local SortScreenBoxLayer = {
}

SortScreenBoxLayer.__index = SortScreenBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local ScreenListLayer= import (".SortScreen.ScreenListLayer");
local UIDropDownLayer = import (".SortScreen.UIDropDownLayer");
-- local BagItem = import (".Bag.BagItem");

function SortScreenBoxLayer:New(_ShowType, parentTransform, onfinished, onloadcomplete)
    local self = {}
    setmetatable(self, SortScreenBoxLayer)
    self._ShowType = _ShowType
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self._uiClass = SortScreenBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.SortScreenBoxLayer", AsyncUI.pack(_ShowType, parentTransform, onfinished), onloadcomplete)
end

function SortScreenBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/SortScreenBox"
    }, oncomplete)
end

function SortScreenBoxLayer:afterpreload(_ShowType, parentTransform, onfinished)


    self.onfinished = onfinished;

    self.ShowType = _ShowType

    LuaResManager:loadRes("TwoStage",'SortScreenBox'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(0,0,0)
    end, true, false));
    
    local confirmBtn = Util.FindChild(self.gameObject.transform,"confirmBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onConfirmBtnClick()
    end, true, false));
    local cancelBtn = Util.FindChild(self.gameObject.transform,"cancelBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onCancelBtnClick()
    end, true, false));


    self.tr_HeroScreen = Util.FindChild(self.gameObject.transform,"HeroScreenDown")
    self.tr_DressScreen = Util.FindChild(self.gameObject.transform,"DressScreenDown")
    self.tr_StoneScreen = Util.FindChild(self.gameObject.transform,"StoneScreenDown")

    

    local HeroDressDropDownTable = {GetUITransTex(10523), GetUITransTex(10046), GetUITransTex(10050), GetUITransTex(10049)}
    local StoneDropDownTable = {GetUITransTex(10046), GetUITransTex(10047), GetUITransTex(10048), GetUITransTex(10049)}
    local DropUpDownTable = {GetUITransTex(10052), GetUITransTex(10053)}

    self.HeroDropDown = Util.FindChild(self.gameObject.transform,"HeroDropDown")
    self.HeroDropDownLayer = UIDropDownLayer:Init(HeroDressDropDownTable, self.HeroDropDown, AsyncUI.action(function (index)
        self:ChangeSortScreen(3,index)
        self:RefeshSortItem(1)
    end, true, false))
    self.DressDropDown = Util.FindChild(self.gameObject.transform,"DressDropDown")
    self.DressDropDownLayer =UIDropDownLayer:Init(HeroDressDropDownTable, self.DressDropDown, AsyncUI.action(function (index)
        self:ChangeSortScreen(4,index)
        self:RefeshSortItem(1)
    end, true, false))
    self.StoneDropDown = Util.FindChild(self.gameObject.transform,"StoneDropDown")
    self.StoneDropDownLayer =UIDropDownLayer:Init(StoneDropDownTable, self.StoneDropDown, AsyncUI.action(function (index)
        self:ChangeSortScreen(6,index)
        self:RefeshSortItem(3)
    end, true, false))
    self.DropUpDown = Util.FindChild(self.gameObject.transform,"DropUpDown")
    self.DropUpDownLayer =UIDropDownLayer:Init(DropUpDownTable, self.DropUpDown, AsyncUI.action(function (index)
        self:ChangeSortScreen(5,index)
        self:RefeshSortItem(1)
    end, true, false))

    self.HeroscreenList = {};
    self.DressscreenList = {};
    self.StonescreenList = {};
    for i=0,self.tr_HeroScreen.childCount - 1 do
        local ScreenListL = ScreenListLayer:Init(self.tr_HeroScreen:GetChild(i), AsyncUI.action(function (index)
            self:ChangeSortScreen(1,index)
            self:RefeshSortItem(1)
        end, true, false))
        table.insert( self.HeroscreenList, ScreenListL )
    end
    for i=0,self.tr_DressScreen.childCount - 1 do
        local ScreenListL = ScreenListLayer:Init(self.tr_DressScreen:GetChild(i), AsyncUI.action(function (index)
            self:ChangeSortScreen(2,index)   
            self:RefeshSortItem(2)
        end, true, false))
        table.insert( self.DressscreenList, ScreenListL )
    end
    for i=0,self.tr_StoneScreen.childCount - 1 do
        local ScreenListL = ScreenListLayer:Init(self.tr_StoneScreen:GetChild(i), AsyncUI.action(function (index)
            self:ChangeSortScreen(1,index)   
            self:RefeshSortItem(3)
        end, true, false))
        table.insert( self.StonescreenList, ScreenListL )
    end

    self.SortIndexH = 0;
    self.SortIndexD = 0;
    self.SortIndexS = 0;
    self.SortUpdown = 0;
    self.heroScreen = {}
    self.dressScreen = {}
    self.stoneScreen = {}
    self.Change = false;
    self.newList = {};
    self.HDSort = 1;
    self.UDSort = 1;
    self.SDSort = 1;

    self:Show(true);

    return self

end

function SortScreenBoxLayer:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
        self:CloseAllTaype();
        self:SetLocalInfo();
        self:RefeshSortItem(self.ShowType);

        if self.ShowType == 1 then
            self.HeroDropDown.gameObject:SetActive(true);
            self.tr_HeroScreen.gameObject:SetActive(true);

        elseif self.ShowType == 2 then
            self.DressDropDown.gameObject:SetActive(true);
            self.tr_DressScreen.gameObject:SetActive(true);

        elseif self.ShowType == 3 then
            self.StoneDropDown.gameObject:SetActive(true);
            self.tr_StoneScreen.gameObject:SetActive(true);
        end

        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onCancelBtnClick();
        end, true, false));
    end
    if not(bool) then
        -- if condition then
        --     -- body
        -- end

        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

--关闭所有子页面
function SortScreenBoxLayer:CloseAllTaype()
    self.HeroDropDown.gameObject:SetActive(false);
    self.DressDropDown.gameObject:SetActive(false);
    self.StoneDropDown.gameObject:SetActive(false);
    self.tr_HeroScreen.gameObject:SetActive(false);
    self.tr_DressScreen.gameObject:SetActive(false);
    self.tr_StoneScreen.gameObject:SetActive(false);
end

function SortScreenBoxLayer:onConfirmBtnClick()
    self:SaveLocalInfo()
    self.onfinished()
    self:Show(false);
    destroy(self.gameObject);
end

function SortScreenBoxLayer:onCancelBtnClick()
    -- self.onfinished()
    self:Show(false);
    destroy(self.gameObject);
end

--获取本地存储的筛选选项数据
function SortScreenBoxLayer:SetLocalInfo(  )
    if LG.LocalInfoMgr.Info.UG_SortH ~= 0 then
        self.SortIndexH = LG.LocalInfoMgr.Info.UG_SortH;
    else    
        self.SortIndexH = 1
        LG.LocalInfoMgr.Info.UG_SortH = 1
    end
    if LG.LocalInfoMgr.Info.UG_SortD ~= 0 then
        self.SortIndexD = LG.LocalInfoMgr.Info.UG_SortD;
    else
        self.SortIndexD = 1
        LG.LocalInfoMgr.Info.UG_SortD = 1
    end
    if LG.LocalInfoMgr.Info.SortS ~= 0 then
        self.SortIndexS = LG.LocalInfoMgr.Info.SortS;
    else
        self.SortIndexS = 1
        LG.LocalInfoMgr.Info.SortS = 1
    end
    if LG.LocalInfoMgr.Info.UG_SortUD ~= 0 then 
        self.SortUpdown = LG.LocalInfoMgr.Info.UG_SortUD;
    else
        self.SortUpdown = 1
        LG.LocalInfoMgr.Info.UG_SortUD = 1
    end

    if LG.LocalInfoMgr.Info.UG_ScreenH ~= nil then
        self.heroScreen = LG.LocalInfoMgr.Info.UG_ScreenH;
    else
        LG.LocalInfoMgr.Info:Awake();
        for i=1,20 do
            LG.LocalInfoMgr.Info.UG_ScreenH:Add(i);
        end
        self.heroScreen = LG.LocalInfoMgr.Info.UG_ScreenH;
    end
    if LG.LocalInfoMgr.Info.UG_ScreenD ~= nil then
        self.dressScreen = LG.LocalInfoMgr.Info.UG_ScreenD;
    else
        LG.LocalInfoMgr.Info:Awake();
        for i=1,20 do
            LG.LocalInfoMgr.Info.UG_ScreenD:Add(i);
        end
        self.dressScreen = LG.LocalInfoMgr.Info.UG_ScreenD;
    end
    if LG.LocalInfoMgr.Info.ScreenS ~= nil then
        self.stoneScreen = LG.LocalInfoMgr.Info.ScreenS;
    else
        LG.LocalInfoMgr.Info:Awake();
        for i=1,21 do
            LG.LocalInfoMgr.Info.ScreenS:Add(i);
        end
        self.stoneScreen = LG.LocalInfoMgr.Info.ScreenS;
    end

    if self.ShowType == 1 then
        for i=0,self.heroScreen.Count - 1 do
            table.insert(  self.newList, self.heroScreen[i] )
        end

        self.HDSort = self.SortIndexH;
    elseif self.ShowType == 2 then
        for i=0,self.dressScreen.Count - 1 do
            table.insert(  self.newList, self.dressScreen[i] )
        end
        
        self.HDSort = self.SortIndexD;
    elseif self.ShowType == 3 then
        for i=0,self.stoneScreen.Count - 1 do
            table.insert(  self.newList, self.stoneScreen[i] )
        end
        
        self.SDSort = self.SortIndexS;
    end

    self.UDSort = self.SortUpdown;

    LG.LocalInfoMgr.Save();

end

--存储本地筛选选项数据
function SortScreenBoxLayer:SaveLocalInfo()
    LG.LocalInfoMgr.Info.UG_SortH = self.SortIndexH;
    LG.LocalInfoMgr.Info.UG_SortD = self.SortIndexD;
    LG.LocalInfoMgr.Info.SortS = self.SortIndexS;
    LG.LocalInfoMgr.Info.UG_SortUD = self.SortUpdown;
    LG.LocalInfoMgr.Info.UG_ScreenH = self.heroScreen;
    LG.LocalInfoMgr.Info.UG_ScreenD = self.dressScreen;
    LG.LocalInfoMgr.Info.ScreenS = self.stoneScreen;
    if self.Change then
        if self.ShowType == 1 then
            LG.LocalInfoMgr.Info.UG_ScreenH:Clear()
            for i=1,#self.newList do
                LG.LocalInfoMgr.Info.UG_ScreenH:Add(self.newList[i])
            end
            LG.LocalInfoMgr.Info.UG_SortH = self.HDSort;
        elseif self.ShowType == 2 then
            LG.LocalInfoMgr.Info.UG_ScreenD:Clear()
            for i=1,#self.newList do
                LG.LocalInfoMgr.Info.UG_ScreenD:Add(self.newList[i])
            end
            LG.LocalInfoMgr.Info.UG_SortD = self.HDSort;
        elseif self.ShowType == 3 then
            LG.LocalInfoMgr.Info.ScreenS:Clear()
            for i=1,#self.newList do
                LG.LocalInfoMgr.Info.ScreenS:Add(self.newList[i])
            end
            LG.LocalInfoMgr.Info.SortS = self.SDSort;
        end

        LG.LocalInfoMgr.Info.UG_SortUD = self.UDSort;

        self.Change = false;
    end
    LG.LocalInfoMgr.Save();
end


function SortScreenBoxLayer:RefeshSortItem(type)
    if type == 1 then
        for i,v in ipairs(self.HeroscreenList) do
            v:RefeshLayer(self.newList)
        end
        self.HeroDropDownLayer:RefeshLayer(self.HDSort)
    elseif type == 2 then
        for i,v in ipairs(self.DressscreenList) do
            v:RefeshLayer(self.newList)
        end
        self.DressDropDownLayer:RefeshLayer(self.HDSort)
    elseif type == 3 then
        for i,v in ipairs(self.StonescreenList) do
            v:RefeshLayer(self.newList)
        end
        self.StoneDropDownLayer:RefeshLayer(self.SDSort)
    end
    self.DropUpDownLayer:RefeshLayer(self.UDSort)
end

function SortScreenBoxLayer:ChangeSortScreen(type, index)
    self.Change = true;
    local In = false;
    if type == 1 or type == 2 then
        for i=1, #self.newList do
            if index == self.newList[i] then
                for i=1,#self.newList do
                    if self.newList[i] == tonumber(index) then
                        table.remove( self.newList, i)
                    end
                end
                
                In = true;
                return
            end
        end

        if In == false then
            table.insert( self.newList, tonumber(index))
        end
    elseif type == 3 or type == 4 then 
        self.HDSort = index
    elseif type == 5 then 
        self.UDSort = index
    elseif type == 6 then 
        self.SDSort = index
    end
end


AsyncUI.install(SortScreenBoxLayer, "ControllerLayer.TwoStageBox.SortScreenBoxLayer", 4, true)
return SortScreenBoxLayer