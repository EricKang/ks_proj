local SignControllerLayer = {
}

SignControllerLayer.__index = SignControllerLayer;

local LuaResManager = require("Utils.LuaResManager");
local User = require "Entity.User"

local ActiveConfig = require "Config.ActiveConfig"

local SignItem = import (".Sign.SignItem");

function SignControllerLayer:New(parentTransform, _Type,onfinished, onAllfinish) 
    local self = {}; 
    setmetatable(self, SignControllerLayer); 
    self.onfinished = onfinished;
    self.onAllfinish = onAllfinish;
    self.Type = _Type;

    LuaResManager:loadRes("Sign",'SignController'  ,function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform 
        --copyBlackBorder(self.transform);
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one

        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
	end);

    self.bg = self.transform:Find("box").gameObject
    self.bg2 = self.transform:Find("box2").gameObject

    self.title = self.transform:Find("box/title"):GetComponent("Text");

    self.backBtn = self.transform:Find("box/backBtn"):GetComponent("JButton")
    if self.Type == 1 then
        self.backBtn:SetOnClickLuaCallback(function ()
            self:onBackBtnClick()
        end);
    end
    self.SignDic = ActiveConfig:getSignCfg() or {}

    self.bagItems = {};
    self.bagItems2 = {};
    self.tr_itemRoot = self.gameObject.transform:Find("box/GetItemList");
    self.tr_itemRoot2 = self.gameObject.transform:Find("box2/GetItemList");
    LuaResManager:loadRes("Sign",'SignItem'  ,function ( _prefab )
        self.go_item = newObject(_prefab);
        self.go_item.transform:SetParent(self.tr_itemRoot);
        self.go_item.transform.localPosition = Vector3.zero
        self.go_item.transform.localScale = Vector3.one
    end);
    for k,v in pairs(self.SignDic) do
        local go = GameObject.Instantiate(self.go_item)
        go.transform:SetParent(self.tr_itemRoot);
        go.transform.localPosition = Vector3.zero
        go.transform.localScale = Vector3.one
        table.insert(self.bagItems, go)

        local go2 = GameObject.Instantiate(self.go_item)
        go2.transform:SetParent(self.tr_itemRoot2);
        go2.transform.localPosition = Vector3.zero
        go2.transform.localScale = Vector3.one
        table.insert(self.bagItems2, go2)
    end

    self.go_item:SetActive(false);

    self:Show(true);

    return self;  
end

function SignControllerLayer:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
        -- self:RefeshTitle();
        self:RefeshMoonCardItems();
        self:RefeshSign( )
        self:SetOtherInfo()
    end
    if not(bool) then
        
    end

    if bool then
        --返回键注册
        DD:AddBackBtn(function (  )
            self:onBackBtnClick()
        end);
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end

end

--刷新标题栏
function SignControllerLayer:RefeshTitle()
    self.tex_jinbi.text = GBIns:getGold();
    self.tex_zuanshi.text = GBIns:getGem();
    self.tex_tili.text = GBIns:getTili();
end

function SignControllerLayer:onBackBtnClick()
    self:Show(false);
    self.onfinished();
    destroy(self.gameObject);
end
function SignControllerLayer:onBackHomeBtnClick()
    self:Show(false);
    destroy(self.gameObject);
    self.onAllfinish();
end

function SignControllerLayer:onDestroy()
end
--刷新道具
function SignControllerLayer:RefeshMoonCardItems()
    local index = 1
    
    for k,v in pairs(self.SignDic) do
        self.bagItems[index] = SignItem:SetItem(self.bagItems[index].gameObject, index , v, function ()
            
        end,function (  )
            
        end)
        self.bagItems2[index] = SignItem:SetItem(self.bagItems2[index].gameObject, index , v, function ()
            
        end,function (  )
            
        end)
         
        index = index + 1
    end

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
    self.title.text = m .. GetUITransTex(10447)
end

function SignControllerLayer:RefeshSign( )
    local Activeinfo = GBIns:getActivity()

    local GetCount = Activeinfo.moth_signdays
    for i=1,GetCount do
        self.bagItems[i]:SetGet(true)
        self.bagItems2[i]:SetGet(true)
    end
    if GetCount + 1 <= #self.bagItems then
        self.bagItems[GetCount + 1]:MakeSelect(true)
        self.bagItems2[GetCount + 1]:MakeSelect(true)
    end
end

function SignControllerLayer:SetOtherInfo( )   
    if self.Type == 1 then
        self.bg:SetActive(true)
        self.bg2:SetActive(false)
    else
        self.bg:SetActive(false)
        self.bg2:SetActive(true)
    end
end

return SignControllerLayer