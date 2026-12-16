local AsyncUI = require("Utils.AsyncUI")
local NewSignControllerLayer = {
}

NewSignControllerLayer.__index = NewSignControllerLayer;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local ActiveConfig = require "Config.ActiveConfig"

local SignItem = import (".Sign.NewSignItem");
local TotalSignItem = import (".Sign.TotalSignItem");


function NewSignControllerLayer:New(parentTransform, isShowPs, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, NewSignControllerLayer)
    self.parentTransform = parentTransform
    self.isShowPs = isShowPs
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = NewSignControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.NewSignControllerLayer", AsyncUI.pack(parentTransform, isShowPs, onfinished, onAllfinish), onloadcomplete)
end

function NewSignControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Sign/NewSignController"
    }, oncomplete)
end

function NewSignControllerLayer:afterpreload(parentTransform, isShowPs, onfinished, onAllfinish)


    self.onfinished = onfinished;
    self.onAllfinish = onAllfinish;


    self.isShowPs=isShowPs;
    LuaResManager:loadRes("Sign",'NewSignController'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform 
        _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
	end, true, false));

    self.bg = self.transform:Find("box").gameObject

    self.title = self.transform:Find("box/tt"):GetComponent("Text");

    self.backBtn = self.transform:Find("box/backBtn"):GetComponent("JButton")
    self.backBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackBtnClick()
    end, true, false));

    self.SignDic = ActiveConfig:getSignCfg() or {}
    self.TotalSignDic = ActiveConfig:getTotalSignCfg() or {}

   

    self.signDays=self.transform:Find("box/dayBg/num"):GetComponent("Text")



    self.signItems = {};
    for i=1,7 do
        local go= self.gameObject.transform:Find("box/GetItemList/signItem"..i).gameObject;
        table.insert(self.signItems, go)
    end


    self.totalSignItems = {};
    for i=1,3 do
        local go= self.gameObject.transform:Find("box/dayItem"..i).gameObject;
        table.insert(self.totalSignItems, go)
    end

    --加载页数
    local days=#self.SignDic;


    self.pageIdx=1;
    self.pageMax=math.ceil(days/7);


    self.goL=self.transform:Find("box/arrow/btnL/icon1").gameObject
    self.BtnL = self.transform:Find("box/arrow/btnL"):GetComponent("JButton")
    self.BtnL:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnChangePageClick(true)
    end, true, false));

    self.goR=self.transform:Find("box/arrow/btnR/icon1").gameObject
    self.BtnR = self.transform:Find("box/arrow/btnR"):GetComponent("JButton")
    self.BtnR:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnChangePageClick(false)
    end, true, false));

    self.IdxBtns={}
    local pGo=self.transform:Find("box/arrow/items/item").gameObject
    for i=1,self.pageMax do 
        local it={};
        local go=newObject(pGo);
        go.transform:SetParent(pGo.transform.parent);
        go.transform.localScale=Vector3(1,1,1);
        go.transform.localPosition=Vector3(0,0,0);
        go.transform:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
            self:ChangePage(i)
        end, true, false));
        it.go=go.transform:Find("icon1").gameObject;
        it.go:SetActive(false);
        it.index=i;
        table.insert( self.IdxBtns, it );
    end
    pGo:SetActive(false);


    
    
    self:Show(true);

    return self

end

function NewSignControllerLayer:OnChangePageClick(isLeft)
    self.goL:SetActive(true);
    self.goR:SetActive(true);
    if isLeft then
        self.pageIdx=self.pageIdx-1;
        if self.pageIdx<=1 then
            self.pageIdx=1
            self.goL:SetActive(false);
        end
    else
        self.pageIdx=self.pageIdx+1;
        if self.pageIdx>=self.pageMax then
            self.pageIdx=self.pageMax
            self.goR:SetActive(false);
        end
    end
    self:ChangePage(self.pageIdx);



end

function NewSignControllerLayer:ChangePage(page)
    self.pageIdx=page;

    for i=1,#self.IdxBtns do
        self.IdxBtns[i].go:SetActive(false);
    end
    self.IdxBtns[self.pageIdx].go:SetActive(true);

    self.goL:SetActive(true);
    self.goR:SetActive(true);
    if self.pageIdx==1 then
        self.goL:SetActive(false);
    end
    if self.pageIdx==self.pageMax then
        self.goR:SetActive(false);
    end

    local Activeinfo = GBIns:getActivity()
    local GetCount = Activeinfo.moth_signdays
    local fromNum=(page-1)*7+1;
    local endNum=page*7;
    if endNum>#self.SignDic then
        endNum=#self.SignDic;
    end
    for i=1,7 do
        self.signItems[i].gameObject:SetActive(false);
    end
    local index=1;
    for i=fromNum,endNum do
        self.signItems[index].gameObject:SetActive(true);
        self.signItems[index] = SignItem:SetItem(self.signItems[index].gameObject, i , self.SignDic[i])
        if i<=GetCount then
            self.signItems[index]:SetGet(true)
        else
            self.signItems[index]:SetGet(false)
        end
        index=index+1;
    end

end


function NewSignControllerLayer:Show(bool)
    enableUICameraBlur(bool)
    self.gameObject:SetActive(bool);
    if bool then
        self:RefeshInfo();
        self:RefeshSign(self.isShowPs)
    end
    if not(bool) then
        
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


function NewSignControllerLayer:onBackBtnClick()
    self:Show(false);
    self.onfinished();
    destroy(self.gameObject);
end
function NewSignControllerLayer:onBackHomeBtnClick()
    self:Show(false);
    destroy(self.gameObject);
    self.onAllfinish();
end

function NewSignControllerLayer:onDestroy()
end
--刷新道具
function NewSignControllerLayer:RefeshInfo()


    local stime = GBIns:getServerDateStamp( )
    local mon = os.date("%m", stime);
    local m = ""
    if mon == "01" then
        m = GetUITransTex(10524)
    elseif mon == "02" then
        m = GetUITransTex(10525)
    elseif mon == "03" then
        m = GetUITransTex(10526)
    elseif mon == "04" then
        m = GetUITransTex(10527)
    elseif mon == "05" then
        m = GetUITransTex(10528)
    elseif mon == "06" then
        m = GetUITransTex(10529)
    elseif mon == "07" then
        m = GetUITransTex(10530)
    elseif mon == "08" then
        m = GetUITransTex(10531)
    elseif mon == "09" then
        m = GetUITransTex(10532)
    elseif mon == "10" then
        m = GetUITransTex(10533)
    elseif mon == "11" then
        m = GetUITransTex(10534)
    elseif mon == "12" then
        m = GetUITransTex(10535)
    end
    if isENChannel() then
            self.title.text = m .. " "..GetUITransTex(10447)
    else
        self.title.text = m ..GetUITransTex(10447)
    end
    
end


function NewSignControllerLayer:RefeshSign(isShowPs)
    local Activeinfo = GBIns:getActivity()

    local GetCount = Activeinfo.moth_signdays



    local page=math.ceil((GetCount+1)/7);
    self:ChangePage(page);

    local fromNum=(page-1)*7+1;
    local endNum=page*7;
    if endNum>#self.SignDic then
        endNum=#self.SignDic;
    end

    local index=1;
    local indexNow=1;
    for i=fromNum,endNum do
        if i==GetCount then
            indexNow=index;
        end
        index=index+1;
    end



    if GetCount==0 then
        self.signDays.text=1;
    else
        self.signDays.text=GetCount;
    end

    if isShowPs then
        self.signItems[indexNow]:ShowPs()
    end


    for i=1,3 do
        if self.TotalSignDic[i] then
            self.totalSignItems[i].gameObject:SetActive(true)
            self.totalSignItems[i] = TotalSignItem:SetItem(self.totalSignItems[i].gameObject, self.TotalSignDic[i].num , self.TotalSignDic[i].item,GetCount,AsyncUI.action(function (  )
                self:RefeshSign(false);
            end, true, false))
        else
            self.totalSignItems[i].gameObject:SetActive(false)
        end
    end

    local cumulasign_rew = Activeinfo.cumulasign_rew;
    if cumulasign_rew~= nil and cumulasign_rew~= "" then
        for i=1,#cumulasign_rew do
            for j=1,3 do
                if self.totalSignItems[j].Index==cumulasign_rew[i] then
                    self.totalSignItems[j]:SetGet(true)
                end
            end
        end
    end



end



AsyncUI.install(NewSignControllerLayer, "ControllerLayer.NewSignControllerLayer", 5, true)
return NewSignControllerLayer