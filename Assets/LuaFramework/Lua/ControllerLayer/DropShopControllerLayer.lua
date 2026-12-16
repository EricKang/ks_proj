local AsyncUI = require("Utils.AsyncUI")
local DropShopControllerLayer = {
}

DropShopControllerLayer.__index = DropShopControllerLayer;

local LuaResManager = require("Utils.LuaResManager");

local ItemDic = require "Config.ItemDic"

local DropShopCostItem = import (".DropShop.DropShopCostItem");
local DropShopItem = import (".DropShop.DropShopItem");
local DropShopPopBox= import (".DropShop.DropShopPopBox");
local RuleBoxLayer = import(".TwoStageBox.RuleBoxLayer")
local ActiveConfig = import("Config.ActiveConfig")

function DropShopControllerLayer:New(parentTransform, onfinished, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, DropShopControllerLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self._uiClass = DropShopControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.DropShopControllerLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish), onloadcomplete)
end

function DropShopControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/DropShop/DropShopController"
    }, oncomplete)
end

function DropShopControllerLayer:afterpreload(parentTransform, onfinished, onAllfinish)




    self.onfinished = onfinished;
    self.onAllfinish = onAllfinish;

    LuaResManager:loadRes("DropShop",'DropShopController'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform
        --copyBlackBorder(self.transform);
        _go.transform:SetParent(parentTransform);
        _go.transform.localPosition = Vector3.zero
        _go.transform.localScale = Vector3.one
        local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
        ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
	end, true, false));


    local backBtn = Util.FindChild(self.gameObject.transform,"backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackBtnClick()
    end, true, false));
    local backHomeBtn = Util.FindChild(self.gameObject.transform,"backHome"):GetComponent("JButton"):SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onBackHomeBtnClick()
    end, true, false));
    self.roleRoot = self.transform:Find("roleRoot")

    self.tex_time = self.transform:Find("EventTime"):GetComponent("Text");

    --系统规则
    self.RuleBtn = Util.FindChild(self.gameObject.transform,"RuleBtn"):GetComponent("JButton")
    self.RuleBtn:SetOnClickLuaCallback(AsyncUI.action(function ()
        self:onRuleBtnClick()
    end, true, false));
    

    --返回键注册
    DD:AddBackBtn(AsyncUI.action(function (  )
        self:onBackBtnClick();
    end, true, false));

    self.dropShopPopBox=DropShopPopBox:New(self.transform:Find("DropShopPopBox"),AsyncUI.action(function ( id,num )
        GBIns:buyDropShop(id,num,AsyncUI.action(function (data)

            local isHave=false;
            for i=1,#self.buy_state do
                local bstate= self.buy_state[i];
                if bstate.id== id then
                    bstate.buy_num=data.buy_num;
                    bstate.buy_time=data.buy_time;
                    isHave=true;
                end
            end
            if not isHave then
                data.id=id
                table.insert( self.buy_state,data )
            end

            --刷新GBIns数据
            isHave=false;
            for i=1,#GBIns.dropShop do
                local bstate= GBIns.dropShop[i];
                if bstate.id== id then
                    bstate.buy_num=data.buy_num;
                    bstate.buy_time=data.buy_time;
                    isHave=false;
                end
            end
            if not isHave then
                data.id=id
                table.insert( GBIns.dropShop,data )
            end


            self:RefeshItems();
            self:RefeshIcons();
        end, true, false), AsyncUI.action(function (  )
            
        end, true, false))
    end, true, false));


    self.dropShopItems = {};
    self.go_item=self.transform:Find("DropShopItem").gameObject
    self.go_item:SetActive(false);
    self:newScroll( );

    self:GetConfig();


    --刷新货币
    local go_Iconitem=self.transform:Find("icons/icon").gameObject
    go_Iconitem:SetActive(false);
    self.icons={};
    for i=1,#self.itemids do
        local go=newObject(go_Iconitem);
        go.transform:SetParent(go_Iconitem.transform.parent);
        go.transform.localScale=Vector3(1,1,1)
        go:SetActive(true);
        local dsci=DropShopCostItem:New(go.transform);
        local it={};
        it.id=tonumber(self.itemids[i]);
        it.num=GBIns:getItemCountById(it.id);
        dsci:SetItem(it);
        table.insert( self.icons,dsci );
    end




    self:Show(true);


    GBIns:getDropShopBuyState(AsyncUI.action(function ( data )
        self.buy_state=data;
        self:RefeshItems()
    end, true, false), AsyncUI.action(function (  )
        
    end, true, false))
    self:LoadHeroFg(10023)

    return self

end

--排序
function DropShopControllerLayer:GetItemList()
    --获取道具列表
    self.ShowList = {};
    
    for i=1,#self.itemList do

        local il=self.itemList[i];
        il.buy_state=nil;
        il.idx=i;
        il.sortIdx=1;
        for j=1,#self.buy_state do
            local bs=self.buy_state[j];
            if bs.id==il.id then
                il.buy_state=bs;

                local limit_type=il.limit_type;
                local limit_num=il.limit_num;
                local buy_state=bs;
                --全卖完了
                if limit_type>0 then
                    if buy_state.buy_num>=limit_num then
                        il.sortIdx=0;
                    end
                end
            end
            
        end
        table.insert(self.ShowList,il);
    end


    --先按照id排序
    table.sort(self.ShowList, AsyncUI.action(function(a,b)

        if a.sortIdx == b.sortIdx then
            return a.id < b.id
        else
            return b.sortIdx < a.sortIdx
        end


        --return b.id > a.id
    end, true, false))

    --再按照是否完成排序
    --table.sort(self.ShowList, function(a,b)
    --    return b.sortIdx < a.sortIdx
    --end)

    for i=1,#self.ShowList do
        self.ShowList[i].idx=i;
    end

end


--刷新货币
function DropShopControllerLayer:RefeshIcons()
    for i=1,#self.icons do
       self.icons[i]:RefeshItem();
    end
end

--显示系统规则
function DropShopControllerLayer:onRuleBtnClick()
    return AsyncUI.run(function()

    local RuleBox = AsyncUI.new(RuleBoxLayer, getRootPos(), 17)
    RuleBox.gameObject.layer = 5


    end)
end

function DropShopControllerLayer:GetConfig()
  
    local cfg=ActiveConfig.Cfgs["dropShopCfg"]
    self.startTime=cfg.start_time;
    self.endTime=cfg.end_time;
    self.itemList=cfg.list;

    for i=1,#self.itemList do
        local item=self.itemList[i];
        item.cost2=json.decode(item.cost)
        item.reward2=json.decode(item.reward)
    end
    
    self.itemids={}
    local items=cfg.expire_items;
    for i=1,#items do
        local itemid=items[i];
        table.insert( self.itemids,itemid )
    end

    local startTime = ActiveConfig:getStartTime(cfg)
    local endTime = ActiveConfig:getEndTime(cfg)
    if tonumber(startTime) == 0 or tonumber(endTime) == 0 then
        self.tex_time.text = ""
    else
        local d1 = timeStampToDay(startTime , ".")
        local d2 = timeStampToDay(endTime, ".")
        self.tex_time.text =GetUITransTex(10708)..": " ..d1 .. " - " .. d2;
    end
end

function DropShopControllerLayer:onDestroy()
end

function DropShopControllerLayer:Show(bool)
    self.gameObject:SetActive(bool);
    if bool then
        
    end
    if not(bool) then
        
    end
end


function DropShopControllerLayer:onBackBtnClick()
    self.onfinished();
    self:Show(false);
    destroy(self.gameObject);
    --删除一个返回键
    DD:DelOneBackBtn()
end
function DropShopControllerLayer:onBackHomeBtnClick()
    self.onAllfinish();
    self:Show(false);
    destroy(self.gameObject);
    --删除所有返回键
    DD:EmptyBackBtn()
end

function DropShopControllerLayer:newScroll( )
    self.tr_itemRoot=self.transform:Find("items")
    self.SCView = self.tr_itemRoot:GetComponent("SuperScrollViewController");
    self.SCView:NewScroll(self.go_item, 0 , AsyncUI.action(function ( Tr_item , _ItemId)
        self:_onRefesh(Tr_item, _ItemId)
    end, true, false));
end

--刷新
function DropShopControllerLayer:RefeshItems()
    self:GetItemList();

    self.SCView:ContinueScroll(#self.ShowList)
end

function DropShopControllerLayer:_onRefesh(_transform, ID)

    for k, v in pairs(self.dropShopItems) do
        if v.transform == _transform then
            v:refreshMe(self.ShowList[ID+1])
            return
        end
    end


    local bi = DropShopItem:New(_transform, self.ShowList[ID+1],AsyncUI.action(function (data )
        self.dropShopPopBox:Show(true,data);
    end, true, false));

    table.insert(self.dropShopItems, bi);
end

function DropShopControllerLayer:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end
       --卸载spine
       self:UnLoadHeroFg()
       self.NowFg = sid
   
       local fgName = self.NowFg
   
       --加载spine
       resMgr:LoadFgHeroSelectAysn(
           fgName,
           AsyncUI.action(function(go)
               self.Spine = go
               self.Spine:SetActive(true)
               self.Spine.transform:SetParent(self.roleRoot)
               self.Spine.transform:SetAsFirstSibling()
               -- local Pos3 = UnitConfig.instance():getCfgWithId(self.NowFg).Pos3
               -- local addPos = Vector3(Pos3.x, Pos3.y, 0)
               self.Spine.transform.localPosition = Vector3(0, 0, 0)
               self.Spine.transform.localScale = Vector3(1, 1, 1) * 0.8
               local a = self.Spine:GetComponent("Image")
               self.Spine:GetComponent("Image").raycastTarget = false
           end, true, false)
       )
end

--卸载spine
function DropShopControllerLayer:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine)
    end

    self.Spine = nil
end



AsyncUI.install(DropShopControllerLayer, "ControllerLayer.DropShopControllerLayer", 4, true)
return DropShopControllerLayer