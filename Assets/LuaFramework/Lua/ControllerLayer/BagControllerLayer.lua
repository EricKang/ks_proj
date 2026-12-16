local AsyncUI = require("Utils.AsyncUI")
local BagControllerLayer = {
}

BagControllerLayer.__index = BagControllerLayer;

local LuaResManager = require("Utils.LuaResManager");

local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local ItemDic = require "Config.ItemDic"

local MenuTagItem = import (".MenuTag.MenuTagItem");

local BagItem = import (".Bag.BagItem");


function BagControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, BagControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = BagControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.BagControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function BagControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Bag/BagController",
        "UI/Bag/BagItem",
        "UI/Cover/blankborder"
    }, oncomplete)
end

function BagControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)




    self.onfinished = onfinished;
    self.onAllfinish = onAllfinish;

    LuaResManager:loadRes("Bag",'BagController'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform
        -- copyBlackBorder(self.transform);
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
	end, true, false));

    --标题栏货币
    self.Cur = CurControllerLayer:New(GameObject.Instantiate(DD.Cur),self.transform:Find("title"),
    AsyncUI.action(function ()
        self.Cur:RefeshTitle()
        self.gameObject:SetActive(true)
    end, true, false),AsyncUI.action(function ()
        self:onBackHomeBtnClick()
    end, true, false),nil,5,AsyncUI.action(function (  )
        self.gameObject:SetActive(false)
    end, true, false))

    local backBtn = Util.FindChild(self.gameObject.transform,"backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackBtnClick()
    end, true, false));
    local backHomeBtn = Util.FindChild(self.gameObject.transform,"backHome"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackHomeBtnClick()
    end, true, false));

    --Tag页
    self.MenuTags = {};
    for i=1,5 do
        local Tag = MenuTagItem:SetItem(Util.FindChild(self.gameObject.transform,"TypeItems" .. i).gameObject);
        Tag.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
            self:MakeSelect(i)
        end, true, false));
        table.insert(self.MenuTags,Tag)
    end

    self.sellBtn = Util.FindChild(self.gameObject.transform,"btnSellAll");
    self.sellBtn:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onSellAllClick();
    end, true, false));

    --是否又6星
    self:checkCanSell()


    self.bagItems = {};
    self.tr_itemRoot = Util.FindChild(self.gameObject.transform,"Bag");
    LuaResManager:loadRes("Bag",'BagItem'  ,AsyncUI.action(function ( _prefab )
        self.go_item = newObject(_prefab);
    end, true, false));
    self.go_item.transform:SetParent(self.tr_itemRoot.transform);
    self.go_item:SetActive(false);
    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform,"RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onRuleBtnClick()
    end, true, false));
    

    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:onBackBtnClick();
    end, true, false));

    self:newScroll()


    self:Show(true);

    return self

end

function BagControllerLayer:checkCanSell()
    local isHavestar6=false;
    for k,v in pairs(GBIns.items) do
        local itemJO = ItemDic.instance():getItemCfgWithId(k);
        if v > 0 and k ~= "0" then
            if itemJO.show_type == 1 then
                local hero=GBIns:getHeroById(itemJO.value);
                if hero~=nil and hero.star2 == 6 then
                    isHavestar6=true;
                    break;
                end
            end
        end
    end
    self.MenuTags[5].gameObject:SetActive(isHavestar6) ;
    if self.BagIndex==5 then
        self.sellBtn.gameObject:SetActive(isHavestar6) ;
    else
        self.sellBtn.gameObject:SetActive(false) ;
    end

    if isENChannel() then
        self.MenuTags[5].gameObject:SetActive(false)
    end
end

function BagControllerLayer:onSellAllClick()

    PopTalkBox:ShowContent(10066,AsyncUI.action(function (  )
        GBIns:exchangeHeroPieceItem(AsyncUI.action(function (  )
            self:RefeshBag()
            self.sellBtn.gameObject:SetActive(false) ;
            --self:checkCanSell();
            --self:MakeSelect(6);
        end, true, false))
    end, true, false))
end

--显示系统规则
function BagControllerLayer:onRuleBtnClick()

    TutoInfoBox:ShowMultiTutoImg({12},nil);

end

function BagControllerLayer:onDestroy()
end

function BagControllerLayer:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
        self:MakeSelect(1);
    end
    if not(bool) then
        
    end
end

--Tag页切换
function BagControllerLayer:MakeSelect(index)
	for k,v in pairs(self.MenuTags) do
		v:MakeSelected(false);
	end
	self.MenuTags[index]:MakeSelected(true);
    
    self.BagIndex = index

    self:RefeshBag()


    self:checkCanSell()
end

function BagControllerLayer:onBackBtnClick()
    self.onfinished();
    self:Show(false);
    destroy(self.gameObject);
    --删除一个返回键
    DD:DelOneBackBtn()
end
function BagControllerLayer:onBackHomeBtnClick()
    self.onAllfinish();
    self:Show(false);
    destroy(self.gameObject);
    --删除所有返回键
    DD:EmptyBackBtn()
end

function BagControllerLayer:newScroll( )
    self.SCView = self.tr_itemRoot:GetComponent("SuperScrollViewController");
    self.SCView:NewScroll(self.go_item, 0 , AsyncUI.action(function ( Tr_item , _ItemId)
        self:_onRefesh(Tr_item, _ItemId)
    end, true, false));
end

--刷新背包
function BagControllerLayer:RefeshBag()
    self:GetBagList();

    self.SCView:ContinueScroll(#self.ShowList)
end

function BagControllerLayer:_onRefesh(_transform, ID)
    for k, v in pairs(self.bagItems) do
        if v.transform == _transform then
            v:refreshItem(self.ShowList[ID+1])
            return
        end
    end

    local bi = BagItem:SetItem(_transform, self.ShowList[ID+1],AsyncUI.action(function (_bi)
        self.gameObject:SetActive(true)
        self:RefeshBag()
    end, true, false),AsyncUI.action(function()
        self:onBackHomeBtnClick()
    end, true, false),AsyncUI.action(function (b)
        self.gameObject:SetActive(b)
    end, true, false));

    table.insert(self.bagItems, bi);
end

--排序
function BagControllerLayer:GetBagList()
    --获取道具列表
    self.ShowList = {};
    

    if self.BagIndex==5 then
        for k,v in pairs(GBIns.items) do
            local itemJO = ItemDic.instance():getItemCfgWithId(k);
            if v > 0 and k ~= "0" then
                if itemJO.show_type == 1 then
                    local hero=GBIns:getHeroById(itemJO.value);
                    if hero~=nil and hero.star2 == 6 then
                        table.insert(self.ShowList,k);
                    end
                end
            end
        end
    else
        for k,v in pairs(GBIns.items) do
            local itemJO = ItemDic.instance():getItemCfgWithId(k);
            if v > 0 and k ~= "0" then
                if itemJO.show_type == self.BagIndex then
                    table.insert(self.ShowList,k);
                end
            end
        end
    end

    --排序
    table.sort(self.ShowList, AsyncUI.action(function(a,b)
        local IJOa = ItemDic.instance():getItemCfgWithId(a);
        local IJOb = ItemDic.instance():getItemCfgWithId(b);
        if IJOa.rarity == IJOb.rarity then
            return IJOa.id < IJOb.id
        else
            return IJOa.rarity > IJOb.rarity
        end
    end, true, false))
end




AsyncUI.install(BagControllerLayer, "ControllerLayer.BagControllerLayer", 4, true)
return BagControllerLayer