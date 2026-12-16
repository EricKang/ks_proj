local AsyncUI = require("Utils.AsyncUI")
local CashControllerLayer = {
	--Tag页
        MenuTags = {},
}

CashControllerLayer.__index = CashControllerLayer;

local LuaResManager = require("Utils.LuaResManager");
local UpgradeControllerLayer = require "ControllerLayer.UpgradeControllerLayer"
local NewShopControllerLayer = require "ControllerLayer.NewShopControllerLayer"
local ShopControllerLayer = require "ControllerLayer.ShopControllerLayer"
local CurControllerLayer = require "ControllerLayer.CurControllerLayer"

local PurchaseDic = require "Config.PurchaseConfig"
local PrivilegeDic = require "Config.PrivilegeConfig"
local ActiveConfig = import("Config.ActiveConfig")
local ItemDic = require "Config.ItemDic"

local MenuTagItem = import (".MenuTag.MenuTagItem");
local MoonCardItem = import (".Cash.MoonCardItem");
local SimpleItem = import (".Bag.SimpleItem");
local LvUpFundItem = import (".Cash.LvUpFundItem");
local BigGiftItem = import (".Cash.BigGiftItem");
local QiChengItem = import (".Cash.QiChengItem");
local ChengzhangItem = import (".Cash.ChengzhangItem");
local GrowUpPanel = import(".Cash.GrowUpPanel")
local LvupFundPanel = import(".Cash.LvupFundPanel")
local MoonCardPanel = import(".Cash.MoonCardPanel")
local StartOffPanel = import(".Cash.StartOffPanel")

local JunlingPanel = import(".Cash.JunlingPanel")

local EventDispatcher = require("Common.EventDispatcher")

function CashControllerLayer:New(parentTransform, onfinished, onAllfinish, onLoadFinish, onloadcomplete)
    local self = {}
    setmetatable(self, CashControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.onLoadFinish = onLoadFinish
    self._uiClass = CashControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.CashControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, onLoadFinish), onloadcomplete)
end

function CashControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cash/CashController",
        "UI/Cash/LvUpFundItem",
        "UI/Cash/MoonCardItem",
        "UI/Cash/QiChengItem",
        "UI/Cover/blankborder"
    }, oncomplete)
end

function CashControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish, onLoadFinish)


    self.onfinished = onfinished;
    self.onAllfinish = onAllfinish;

    LuaResManager:loadRes("Cash",'CashController'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        -- copyBlackBorder(self.transform);
        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))

        
        if type(onLoadFinish) == "function" then
            onLoadFinish()
        end
    end, true, false));
    
    --大页面
    self.moonCardPanel = AsyncUI.new(MoonCardPanel, Util.FindChild(self.transform,"MoonCard"))
    self.go_MoonCard = self.moonCardPanel.gameObject
    self.go_FirstShop = Util.FindChild(self.transform,"FirstShop").gameObject
    self.lvUpPanel = AsyncUI.new(LvupFundPanel, Util.FindChild(self.transform,"LvUpFund"))
    self.go_LvUpFund = self.lvUpPanel.gameObject
    -- self.go_BigGift = Util.FindChild(self.transform,"Junling2").gameObject
    self.startOffPanel = AsyncUI.new(StartOffPanel, Util.FindChild(self.transform,"QiCheng"))
    self.go_QiCheng = self.startOffPanel.gameObject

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

    --Tag页
    self.MenuTag =  Util.FindChild(self.transform,"MenuTag").gameObject
	local Tag_Shouchong = MenuTagItem:SetItem(Util.FindChild(self.transform,"ShopTag1").gameObject);
    local Tag_Qicheng = MenuTagItem:SetItem(Util.FindChild(self.transform,"ShopTag2").gameObject);
    local Tag_Junlin = MenuTagItem:SetItem(Util.FindChild(self.transform,"ShopTag3").gameObject);
    local Tag_Heishi = MenuTagItem:SetItem(Util.FindChild(self.transform,"ShopTag4").gameObject);
    
    self.defaultIndex = 2
    local Tag_Jijing = MenuTagItem:SetItem(Util.FindChild(self.transform,"ShopTag5").gameObject);
    local Tag_Chengzhang= MenuTagItem:SetItem(Util.FindChild(self.transform,"ShopTag6").gameObject);--成长礼包
    self.redDotChengZhang = Tag_Chengzhang.transform:Find("notselect/redPoint").gameObject

	Tag_Shouchong.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:MakeSelect(1)
    end, true, false));
    Tag_Qicheng.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:MakeSelect(2)
    end, true, false));
    Tag_Junlin.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:MakeSelect(3)
    end, true, false));
    Tag_Heishi.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:MakeSelect(4)
    end, true, false));
    Tag_Jijing.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:MakeSelect(5)
    end, true, false));
    Tag_Chengzhang.gameObject:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:MakeSelect(6)
    end, true, false));
    self.MenuTags = {};
    table.insert(self.MenuTags,Tag_Shouchong)
    table.insert(self.MenuTags,Tag_Qicheng)
    table.insert(self.MenuTags,Tag_Junlin)
    table.insert(self.MenuTags,Tag_Heishi)
    table.insert(self.MenuTags,Tag_Jijing)
    table.insert(self.MenuTags,Tag_Chengzhang)

    local QiChengDic = ActiveConfig:getQichengCfg()
    local qiChengOpen = true
    if not QiChengDic then
        qiChengOpen = false
    else
        if QiChengDic[1].par == "server" then
            if GBIns.server_days > #QiChengDic then
                qiChengOpen = false
            end
        elseif QiChengDic[1].par == "reg" then
            if GBIns.reg_days > #QiChengDic then
                qiChengOpen = false
            end
        end
    end
    if qiChengOpen == false then
        Tag_Qicheng.gameObject:SetActive(false)
        self.defaultIndex = 3
    end

    local JL = ActiveConfig:getJunlinCfg()

    if #JL == 0 then
        Tag_Junlin.gameObject:SetActive(false)
        self.defaultIndex = 4
    end

	
    local fund = ActiveConfig:getJiJinCfg()
    if fund and fund.cfgs then
    else
        Tag_Jijing.gameObject:SetActive(false)
    end


    --返回
    local backBtn = Util.FindChild(self.transform,"backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackBtnClick()
    end, true, false));
    local backHomeBtn = Util.FindChild(self.transform,"backHome"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackHomeBtnClick()
    end, true, false));

    --月卡红点
    self.redpoint_MoonCard=Tag_Heishi.transform:Find("notselect/redPoint").gameObject;
    --成长基金红点
    self.redpoint_LvUp=Tag_Jijing.transform:Find("notselect/redPoint").gameObject;


    --首充奖励
    self.FirstShopItems = {};
    for i=1,6 do
        table.insert( self.FirstShopItems, Util.FindChild(self.transform,"ShouchongItem" .. i))
    end

    self.BuyFirstShop = Util.FindChild(self.transform,"FirstShopBuyBtn")
    self.CantFristShopBtn = Util.FindChild(self.transform,"CantFristShopBtn")
    self.BuyFirstShop:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnFirstShopBuy()
    end, true, false));
    self.CantFristShopBtn:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        PopBox:ShowPopID(20121)
    end, true, false));
    self.FirstShopText =  Util.FindChild(self.BuyFirstShop.transform,"t"):GetComponent("Text")





    --启程补给


    --君临福利
    self.JLPanel = JunlingPanel:New(self.transform:Find("Junling2"), ActiveConfig:getJunlinCfg())
    -- self.BigGiftItems = {};
    -- self.tr_BigGiftRoot = Util.FindChild(self.transform,"BigGiftList");
    -- LuaResManager:loadRes("Cash",'BigGiftItem'  ,function ( _prefab )
    --     self.BigGift_Item = newObject(_prefab);
    -- end);
    -- self.BigGift_Item.transform:SetParent(self.tr_BigGiftRoot.transform);
    -- self.BigGift_Item:SetActive(false);

    -- self.SCView_BigGift = self.tr_BigGiftRoot:GetComponent("SuperScrollViewController");

    --成长基金

    --成长礼包
    self.growUpPanel = GrowUpPanel:New(self.transform:Find("ChengZhang"))
    self.go_Chengzhang= self.growUpPanel.gameObject;
    self.go_Chengzhang:SetActive(false);



    self.btncashInfo1 = Util.FindChild(self.transform,"btncashInfo1");
    self.btncashInfo1:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnBtncashInfo1Ckick()
    end, true, false));
    self.btncashInfo2 = Util.FindChild(self.transform,"btncashInfo2");
    self.btncashInfo2:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnBtncashInfo2Ckick()
    end, true, false));
    self.btncashInfo1.gameObject:SetActive(true);
    self.btncashInfo2.gameObject:SetActive(true);
    self.Info1_ios= Util.FindChild(self.transform,"Info1_ios").gameObject;
    self.Info1_android= Util.FindChild(self.transform,"Info1_android").gameObject;
    self.Info2= Util.FindChild(self.transform,"Info2").gameObject;
    self.Info1_ios:SetActive(false);
    self.Info1_android:SetActive(false);
    self.Info2:SetActive(false);
    self.Info1_ios.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnBtnClosecashInfo1IosCkick()
    end, true, false));
    self.Info1_android.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnBtnClosecashInfo1AndroidCkick()
    end, true, false));
    self.Info2.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:OnBtnClosecashInfo2Ckick()
    end, true, false));

    self.btncashInfo1.gameObject:SetActive(isJPChannel());
    self.btncashInfo2.gameObject:SetActive(isJPChannel());

    self.PurchaseDic = PurchaseDic.instance()
    self.PrivilegeDic = PrivilegeDic.instance()



    --点击【概率情报】>跳转至官方社区H5页 面。
    self.btncashKr = Util.FindChild(self.transform,"btncashKr");
    self.btncashKr.gameObject:SetActive(false)
    self.btncashKr:GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        UnityEngine.Application.OpenURL("https://m.cafe.naver.com/kingsense/13749")
    end, true, false));


    self:Show(true);

    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI",handler(self,self.onPayServerMsg))

    return self

end

--刷新红点
function CashControllerLayer:checkRedpoint( )
    self.redpoint_MoonCard:SetActive(GBIns:redPoint_canGetYueka( ));
    self.redpoint_LvUp:SetActive(GBIns:redPoint_canGetJijin( ));
    self.redDotChengZhang:SetActive(GBIns:redPoint_haveNewCZPacket())
end

function CashControllerLayer:onPayServerMsg( )

    print("OnCash_onPayRefeshUI "..self.NowSelectTagIndex)
    self:RefeshTitle();
    self:checkRedpoint( );
    --首冲
    if self.NowSelectTagIndex == 1 then
        self:RefeshFirstShop()
    --启程补给
    elseif self.NowSelectTagIndex == 2 then
        self.startOffPanel:onPayServerMsg()
    --君临福利
    elseif self.NowSelectTagIndex == 3 then
        -- self:ContiRefeshBigGift()
        --self:OnBigGiftItemClick(self.SelectBigGiftNow)
        --ShopBox:Hide()
    --黑市补给(月卡)
    elseif self.NowSelectTagIndex == 4 then
        self.moonCardPanel:ContiRefeshMoonCard()
    --成长基金
    elseif self.NowSelectTagIndex == 5 then
        self.lvUpPanel:onPayServerMsg()
    elseif self.NowSelectTagIndex == 6 then
        self.growUpPanel:ContiRefeshChengzhang()
    end
end

function CashControllerLayer:onDestroy()
end

function CashControllerLayer:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
    	self:MakeSelect(self.defaultIndex)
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

--刷新标题栏
function CashControllerLayer:RefeshTitle()
    self.Cur:RefeshTitle()
end

function CashControllerLayer:ClearGC()

end

--Tag页切换
--[[
    1：首充
    2：启程
    3：君临
    4：月卡
    5：基金
    6：成长礼包
]]
function CashControllerLayer:MakeSelect(index)
    if not self:checkActive(index) then
        return
    end

	for k,v in pairs(self.MenuTags) do
		v:MakeSelected(false);
	end
	self.MenuTags[index]:MakeSelected(true);

    self:RefeshTitle()

    self.go_MoonCard:SetActive(false)
    self.go_FirstShop:SetActive(false)
    self.go_LvUpFund:SetActive(false)
    self.JLPanel:SetActive(false)
    self.go_QiCheng:SetActive(false)
    self.go_Chengzhang:SetActive(false);
    self.MenuTag:SetActive(true)

    if index == 1 then
        self.go_FirstShop:SetActive(true)
        self.FirstShopText.text = GetUITransTex(10136)
        self:RefeshFirstShop()

        self.MenuTag:SetActive(false)
    elseif index == 2 then
        self.go_QiCheng:SetActive(true)
        self.startOffPanel:RefeshQiCheng()
    elseif index == 3 then
        self.JLPanel:SetActive(true)
    elseif index == 4 then
        self.go_MoonCard:SetActive(true)
        self.moonCardPanel:RefeshMoonCard()
    elseif index == 5 then
        self.go_LvUpFund:SetActive(true)
        self.lvUpPanel:RefeshLvUpFund()
    elseif index == 6 then
        GBIns:setLvUpPacketTag()
        self.go_Chengzhang:SetActive(true)
        self.growUpPanel:RefeshChengzhang()
    end

    self:checkRedpoint( );

    self.NowSelectTagIndex = index
end

function CashControllerLayer:destroyMe(  )
    destroy(self.gameObject);
    EventDispatcher.instance():removeEvent(self.refresh_handler.ename, self.refresh_handler.el)  
end

function CashControllerLayer:onBackBtnClick()
    self:Show(false);
    self:ClearGC();
    self:destroyMe();
    self:onfinished();
end

function CashControllerLayer:onBackHomeBtnClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    self:Show(false);
    self:ClearGC();
    self:destroyMe();
    self:onAllfinish();
end

---------------------------------------------------------------------------月卡部分
---------------------------------------------------------------------------月卡部分
---------------------------------------------------------------------------月卡部分


---------------------------------------------------------------------------首充部分
---------------------------------------------------------------------------首充部分
---------------------------------------------------------------------------首充部分

--刷新首充
function CashControllerLayer:RefeshFirstShop()
    
    self:GetFirstShopList();
    
    for i,v in ipairs(self.FirstShopItems) do
        v.gameObject:SetActive(false);
    end
    
    for i=1,#self.ShowList_FirstShop do
        self:OnRefeshFirstShop(self.FirstShopItems[i],self.ShowList_FirstShop[i]) 
    end

    self.BuyFirstShop.gameObject:SetActive(false)
    self.CantFristShopBtn.gameObject:SetActive(false)

    local PayInfo = GBIns:GetShouChongInfo()
    if PayInfo == 0 then
        self.FirstShopText.text = GetUITransTex(10652);
        self.BuyFirstShop.gameObject:SetActive(true)
    elseif PayInfo == 1 then
        self.FirstShopText.text = GetUITransTex(10137);
        self.BuyFirstShop.gameObject:SetActive(true)
    elseif PayInfo == 2 then
        -- print("已经首冲")
        self.CantFristShopBtn.gameObject:SetActive(true)
    end
    
end

--刷新单个首充
function CashControllerLayer:OnRefeshFirstShop(_transform, Item)
    local fi = SimpleItem:SetItem(_transform, Item.count, Item.id,nil,AsyncUI.action(function( _bi )
        local itemJo = ItemDic.instance():getItemCfgWithId(Item.id);
        local txt = "<color=#ff0>" .. itemJo.name .. ":</color>" .. itemJo.desc;
        InfoBox:ShowContent(txt, _bi.transform.position)
    end, true, false));
    fi.gameObject:SetActive(true);
end

--从表里拿首充
function CashControllerLayer:GetFirstShopList()
    self.ShowList_FirstShop = {};

    local ShopList = ActiveConfig:getShouChongCfg()

    for k,v in pairs(ShopList) do
        local Item = {}
        Item["count"] = v
        Item["id"] = tonumber(k)
        table.insert(self.ShowList_FirstShop,Item);
    end
end

--首充购买/领取
function CashControllerLayer:OnFirstShopBuy()
    local PayInfo = GBIns:GetShouChongInfo()
    if PayInfo == 0 then
        --跳转到充值页面

        --local layer = NewShopControllerLayer
        local layer = ShopControllerLayer
        local cl = AsyncUI.new(layer, getRootPos() ,AsyncUI.action(function()
            self.gameObject:SetActive(true);
            self:RefeshFirstShop()
        end, true, false),AsyncUI.action(function()
            self:onBackHomeBtnClick()
            -- LG.GB.GoHome(true)
        end, true, false))
    self.gameObject:SetActive(false);
        cl:MakeSelect(2);
    elseif PayInfo == 1 then
        GBIns:GetFirstPay(AsyncUI.action(function ( )
            self:RefeshFirstShop();
            self:RefeshTitle();
        end, true, false),AsyncUI.action(function (  )
            
        end, true, false));
    elseif PayInfo == 2 then
        PopBox:ShowPopID(20121)
    end
end

---------------------------------------------------------------------------成长基金部分
---------------------------------------------------------------------------成长基金部分
---------------------------------------------------------------------------成长基金部分

function CashControllerLayer:OnBtnClosecashInfo1IosCkick(_aaa)
    self.Info1_ios:SetActive(false);
end

function CashControllerLayer:OnBtnClosecashInfo1AndroidCkick(_aaa)
    self.Info1_android:SetActive(false);
end

function CashControllerLayer:OnBtnClosecashInfo2Ckick(_aaa)
    self.Info2:SetActive(false);
end

function CashControllerLayer:OnBtncashInfo1Ckick(_aaa)

    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
        self.Info1_android:SetActive(true);
    elseif _platform == "IOS" then
        self.Info1_ios:SetActive(true);
    else
        self.Info1_android:SetActive(true);
    end
end


function CashControllerLayer:OnBtncashInfo2Ckick(_aaa)
    self.Info2:SetActive(true);
end
---------------------------------------------------------------------------君临福利部分
---------------------------------------------------------------------------君临福利部分
---------------------------------------------------------------------------君临福利部分

--刷新君临福利
function CashControllerLayer:RefeshBigGift()
    -- self.BuyBigGift.gameObject:SetActive(false);
    -- self:GetBigGiftList();
    -- self.SCView_BigGift:NewScroll(self.BigGift_Item,#self.ShowList_BigGift , function (Tr_item , _ItemId)
    --     self:OnRefeshBigGift(Tr_item, _ItemId + 1)
    -- end);
end

--刷新君临福利(不删除原有大礼包,切Tag的时候用)
function CashControllerLayer:ContiRefeshBigGift()
    -- self:GetBigGiftList();
    -- self.SCView_BigGift:ContinueScroll(#self.ShowList_BigGift);
    -- self:RefeshTitle();
end

--刷新单个君临福利
function CashControllerLayer:OnRefeshBigGift(_transform, ID) 
    -- local mi = BigGiftItem:SetItem(_transform, self.ShowList_BigGift[ID]);
    -- mi:SetOnClick(function (_mi)
    --     self:OnBigGiftItemClick(_mi);
    -- end)
    -- table.insert(self.BigGiftItems, mi); 
end

--从表里拿君临福利
function CashControllerLayer:GetBigGiftList()

    self.ShowList_BigGift = {};
    self.BigGiftItems = {};

    local JunlinDic = ActiveConfig:getJunlinCfg()

    for k,v in pairs(JunlinDic) do
        table.insert( self.ShowList_BigGift, v) 
    end

    --按ID排序
    table.sort(self.ShowList_BigGift, AsyncUI.action(function(a,b)
        return a.id < b.id
    end, true, false))
end

--点击单个大礼包
function CashControllerLayer:OnBigGiftItemClick(_bi)
    self.SelectBigGiftNow = _bi
    
    ShopBox:ShowContent(self.SelectBigGiftNow.data,1,AsyncUI.action(function ()
        self:OnBigGiftBuy()
    end, true, false))
end

--大礼包购买
function CashControllerLayer:OnBigGiftBuy()
    if self.SelectBigGiftNow == nil then
        return
    end
    if self.SelectBigGiftNow:IsGet() then
        PopBox:ShowPopID(20159)--礼包已购买
        return
    else
        GBIns:buyRMBItem(self.SelectBigGiftNow.ItemId,AsyncUI.action(function (  )
            self:BuyFail()  
        end, true, false))
    end
end

---------------------------------------------------------------------------启程补给部分
---------------------------------------------------------------------------启程补给部分
---------------------------------------------------------------------------启程补给部分

--购买失败
function CashControllerLayer:BuyFail()
    PopBox:ShowPopID(20120)
end

function CashControllerLayer:checkActive(idx)
    if idx == nil then
        return true
    end

    local indexArr = {ActiveEnum.FP, ActiveEnum.QC, ActiveEnum.JL, nil, ActiveEnum.FUND}
    if not ActiveConfig:isActiveOpen(indexArr[idx]) then
        PopBox:ShowPopID(20070);
        return false
    end
     
    return true
end


AsyncUI.install(CashControllerLayer, "ControllerLayer.CashControllerLayer", 5, true)
return CashControllerLayer