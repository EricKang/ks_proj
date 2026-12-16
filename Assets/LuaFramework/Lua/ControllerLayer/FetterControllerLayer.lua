local AsyncUI = require("Utils.AsyncUI")
local FetterControllerLayer = {

}

FetterControllerLayer.__index = FetterControllerLayer;

local LuaResManager = require("Utils.LuaResManager");

local FetterItem = import (".Fetter.FetterItem");
local PowerFetterItem = import (".Fetter.PowerFetterItem");
local GuideFetterItem = import("ControllerLayer.Guide.GuideFetterItem")
local RuleBoxLayer = import (".TwoStageBox.RuleBoxLayer");
local Relation2Config = import("Config.Relation2Config")

function FetterControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, FetterControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = FetterControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.FetterControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function FetterControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Fetter/FetterController"
    }, oncomplete)
end

function FetterControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)


    self.onfinished = onfinished;
    self.onAllfinish = onAllfinish;


    LuaResManager:loadRes("Fetter",'FetterController'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        -- copyBlackBorder(self.transform);
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
    end, true, false));

    --返回
    local backBtn = Util.FindChild(self.transform,"backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackBtnClick()
    end, true, false));
    local backHomeBtn = Util.FindChild(self.transform,"backHome"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackHomeBtnClick()
    end, true, false));

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform,"RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onRuleBtnClick()
    end, true, false));

    --羁绊

    self.go_fetter=self.transform:Find("HeroList").gameObject;
    self.fetteritems={};
    self.tr_fetteritem_root=self.transform:Find("HeroList/Mask/List");
    self.go_fetteritem=self.tr_fetteritem_root:Find("GuideFetterItem").gameObject;
    self.go_fetteritem:SetActive(false);
    self.go_fetterlist = {}
    --势力

    self.go_power=self.transform:Find("PowerList").gameObject;
    self.poweritems={};
    self.tr_poweritem_root=self.transform:Find("PowerList/Mask/List");
    self.go_poweritem=self.tr_poweritem_root:Find("powerItem").gameObject;
    self.go_poweritem:SetActive(false);


    --按钮
    self.fetterBtn = self.transform:Find("Type").gameObject
    -- self.fetterBtn:SetActive(false)
    local btn_fetter=self.transform:Find("Type/fetterbtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:ShowFetter();
    end, true, false));
    local btn_power=self.transform:Find("Type/powerbtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:ShowPower();
    end, true, false));
    self.btn_fetter_go1=self.transform:Find("Type/fetterbtn/select").gameObject;
    self.btn_fetter_go2=self.transform:Find("Type/fetterbtn/not").gameObject;
    self.btn_power_go1=self.transform:Find("Type/powerbtn/select").gameObject;
    self.btn_power_go2=self.transform:Find("Type/powerbtn/not").gameObject;
    
    self.continue=nil;
    self.continue2=nil;

    self:Show(true);

    return self

end

--显示系统规则
function FetterControllerLayer:onRuleBtnClick()
    --local RuleBox = RuleBoxLayer:New(self.transform, 5)
    if isENChannel()then
        TutoInfoBox:ShowMultiTutoImg({6},nil);
    else
        if self.go_power.activeSelf then
            TutoInfoBox:ShowMultiTutoImg({8},nil);
        else
            TutoInfoBox:ShowMultiTutoImg({6,7},nil);
        end
    end

end

function FetterControllerLayer:InitPower()
   
    if self.coroutine~= nil then
        coroutine.stop(self.coroutine)
        self.coroutine= nil
    end
    self.continue=coroutine.start(
        AsyncUI.action(function()
            local cfgs = Relation2Config.instance():getConfigs()
            for k, v in pairs(cfgs) do
                local itemk = v.id
                local itemv = v
        
                if self.gameObject~= nil then
                    if itemv.type == 1 then
                        --创建新的对象
                        local _go=newObject(self.go_poweritem);
                        _go:SetActive(true);
                        _go.transform:SetParent(self.tr_poweritem_root);
                        _go.transform.localPosition = Vector3( 0, 0, 0);
                        _go.transform.localScale = Vector3( 1, 1, 1);
                        local fi= PowerFetterItem:New(_go);
                        fi:SetItem(itemk);
                        table.insert(self.poweritems , fi);
                        if not AsyncUI.wait(0.01) then return end
                    end
                end
            end

        end, true, false), self.transform
    )

end


function FetterControllerLayer:InitFetter()
    self.go_fetterlist={}
    self.fetteritems = {}
    if self.coroutine2~= nil then
        coroutine.stop(self.coroutine2)
        self.coroutine2= nil
    end
    local FetterList = {}
    local cfgs = Relation2Config.instance():getConfigs()
    for k,v in pairs(cfgs) do
        if v.type == 2 then
            table.insert(FetterList,v)
        end
        
    end

    local fetterUnlock = AsyncUI.action(function(rjo)
        local fetter = GBIns:getShiliWithId(rjo.id)
        if fetter then
            return true
        end
        return false
    end, true, false)
   -- self:SortList(FetterList)
    
    table.sort(
        FetterList,
        AsyncUI.action(function(a, b)
            local ta=0;
            if GBIns:CheckShiliReward(a.id) then
                ta=1;
            end
            local tb=0;
            if GBIns:CheckShiliReward(b.id) then
                tb=1;
            end

            if ta == tb then

                local aWeight = a.id
                local bWeight = b.id
                if fetterUnlock(a) then
                    aWeight = a.id - 100
                end
                if fetterUnlock(b) then
                    bWeight = b.id - 100
                end
                return aWeight < bWeight

            else
                return ta > tb
            end
        end, true, false)
    )


--[[table.sort(
    FetterList,
    function(a, b)
        local ta=0;
        if GBIns:CheckShiliReward(a.id) then
            ta=1;
        end
        local tb=0;
        if GBIns:CheckShiliReward(b.id) then
            tb=1;
        end
        if ta==tb then
            
        end
      
    end
)--]]



    self.continue2=coroutine.start(
        AsyncUI.action(function()
            
            for k, v in pairs(FetterList) do
                --local itemk = v.id
                --local itemv = v
        
                if self.gameObject~= nil then
                    --if itemv.type == 2 then
                        --创建新的对象
                        local _go=newObject(self.go_fetteritem);
                        _go:SetActive(true);
                        _go.transform:SetParent(self.tr_fetteritem_root);
                        _go.transform.localPosition = Vector3( 0, 0, 0);
                        _go.transform.localScale = Vector3( 1, 1, 1);
                        table.insert(self.go_fetterlist,_go)
                        local fi= GuideFetterItem:SetItem(_go,v, AsyncUI.action(function(_pi)
                            --[[for k, v in pairs(self.fetteritems) do
                                v:refreshNum()
                            end--]]
                            self:OnFetterItemCkick(_pi)
                        end, true, false),AsyncUI.action(function ()
                           self:ClearItem()
                           self:InitFetter()      
                           --self.continue2 = nil
                        end, true, false));
                        --fi:SetItem(itemk);
                        --fi:RefeshItem();
                        table.insert(self.fetteritems , fi);
                        if not AsyncUI.wait(0.01) then return end
                    --end
                end
            end

        end, true, false), self.transform
    )






end

function FetterControllerLayer:ClearItem()

    for k,v in pairs(self.go_fetterlist) do
        destroy(v)
    end
end

--[[function FetterControllerLayer:SortList(List)
    local FetterList = List
    
   
    table.sort(
        FetterList,
        function(a, b)
            local ta=0;
            if GBIns:CheckShiliReward(a.id) then
                ta=1;
            end
            local tb=0;
            if GBIns:CheckShiliReward(b.id) then
                tb=1;
            end

            if ta == tb then

                local aWeight = a.id
                local bWeight = b.id
                if fetterUnlock(a) then
                    aWeight = a.id - 100
                end
                if fetterUnlock(b) then
                    bWeight = b.id - 100
                end
                return aWeight < bWeight

            else
                return ta > tb
            end
        end
    )

end
--]]

--点击显示详情
function FetterControllerLayer:OnFetterItemCkick(_hi)
    _hi:Makeselect()
end




function FetterControllerLayer:ShowFetter()
    self.go_power:SetActive(false);
    self.go_fetter:SetActive(true);

    self.btn_fetter_go1:SetActive(true);
    self.btn_fetter_go2:SetActive(false);
    self.btn_power_go1:SetActive(false);
    self.btn_power_go2:SetActive(true);

    for k, v in pairs(self.fetteritems) do  
       -- v:RefeshItem();
    end 

end

function FetterControllerLayer:ShowPower()
    self.go_power:SetActive(true);
    self.go_fetter:SetActive(false);


    self.btn_fetter_go1:SetActive(false);
    self.btn_fetter_go2:SetActive(true);
    self.btn_power_go1:SetActive(true);
    self.btn_power_go2:SetActive(false);


    for k, v in pairs(self.poweritems) do  
        v:RefeshItem();
    end 
end

function FetterControllerLayer:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
    	self:InitFetter();
        self:InitPower();  
    
        self:ShowFetter();
        -- self:ShowPower();
    end
    if not(bool) then
        if self.coroutine2~= nil then
            coroutine.stop(self.coroutine2)
            self.coroutine2= nil
        end
        if self.coroutine~= nil then
            coroutine.stop(self.coroutine)
            self.coroutine= nil
        end
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(AsyncUI.action(function (  )
            self:onBackBtnClick()
        end, true, false));
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end


function FetterControllerLayer:onBackBtnClick()

    self:Show(false);
    self:ClearGC();
    destroy(self.gameObject);
    self.gameObject=nil;
    self:onfinished();
end

function FetterControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false);
    self:ClearGC();
    destroy(self.gameObject);
    self.gameObject=nil;
    self:onAllfinish();
end

function FetterControllerLayer:ClearGC()

end


AsyncUI.install(FetterControllerLayer, "ControllerLayer.FetterControllerLayer", 4, true)
return FetterControllerLayer