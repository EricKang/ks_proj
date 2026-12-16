local DailyItemGetEvent = {}

DailyItemGetEvent.__index = DailyItemGetEvent
local ActiveConfig = import("Config.ActiveConfig")
local SimpleItem = import("ControllerLayer.Bag.SimpleItem")
local ItemDic = import("Config.ItemDic")

--应援补给，行动力补给模板
function DailyItemGetEvent:New(transform,onGetClick)
    local self = {}
    setmetatable(self, DailyItemGetEvent)

    self.gameObject = transform.gameObject
    self.transform = transform

    self.img_banner=self.transform:Find("banner"):GetComponent("Image");
   
    self.tex_time = self.transform:Find("EventTime"):GetComponent("Text");
    self.tex_info = self.transform:Find("EventContent"):GetComponent("Text");
    self.tt = self.transform:Find("tt"):GetComponent("Text");
    self.items = {}
    for i=1,6 do
        table.insert( self.items, self.transform:Find("Items/i" .. i))
    end

    self.btn_get = self.transform:Find("GetBtn"):GetComponent("JButton");

    self.btn_notget = self.transform:Find("NotGetBtn"):GetComponent("JButton");
    self.btn_notget:SetOnClickLuaCallback(function ()
        -- self:OnNotGetClick()
    end);


    self.btn_tex1= self.transform:Find("GetBtn/title"):GetComponent("Text");
    self.btn_tex2= self.transform:Find("NotGetBtn/title"):GetComponent("Text");


    self.tex_leftTime=self.transform:Find("Time"):GetComponent("Text");

    local roleNode = self.transform:Find("roleNode")
    self.roleNode = roleNode.gameObject

    self.roleImg = roleNode:Find("img"):GetComponent("Image")
    self.roleBar = roleNode:Find("bar"):GetComponent("Image")
    self.roleNum = roleNode:Find("num"):GetComponent("Text")
    self.notGetGo = roleNode:Find("get").gameObject
    self.gotGo = roleNode:Find("got").gameObject

    self.gameObject:SetActive(true)

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self:Show(false)

    return self
end


function DailyItemGetEvent:Refesh(lastTime)
    self.lastTime=lastTime;

    self.btn_notget.gameObject:SetActive(true);
    self.btn_get.gameObject:SetActive(true);
    --道具
    for i,v in ipairs(self.items) do
        v.gameObject:SetActive(false);
    end


    self.tt.text = "" .. (self.Cfg.title or "")
    self.tex_info.text = "" .. (self.Cfg.content or "")

    self.tex_time.text=GetUITransTex(10708)..": " ..getDateTimeStampPoint(self.Cfg["start"]).." - "..getDateTimeStampPoint(self.Cfg["end"])


    --显示所有道具
    local Items =ActiveConfig:getRewards(self.Cfg);
    for i,v in ipairs(Items) do
        self.items[i] = SimpleItem:SetItem(self.items[i].transform, v.count, v.id, 1);
        self.items[i].gameObject:SetActive(true);
    end

    if self.Cfg.receive_num ~= nil then
        self.roleNode:SetActive(true)
        local lastGotVer = GBIns.activity.yy_receive_ver
        local curVer = self.Cfg.receive_ver
        local now = GBIns.activity.yy_receive or 0
        if tonumber(lastGotVer) ~= tonumber(curVer) then
            now = 0
        end
        local max = self.Cfg.receive_num or 100
        local reward = JSToItem(self.Cfg.receive_rews)

        self.notGetGo:SetActive(now < max)
        self.gotGo:SetActive(now >= max)

        self.roleBar.fillAmount = now / max
        self.roleNum.text = "<color=#FFE600>" .. now .. "</color>/" .. max
        local itemJo = ItemDic.instance():getItemCfgWithId(reward.id)
        if itemJo then
            self.roleImg.gameObject:SetActive(true)
            self.roleImg.sprite = DD.SkillAtlas[itemJo.icon]
        else
            self.roleImg.gameObject:SetActive(false)
        end
    else
        self.roleNode:SetActive(false)
    end
end

function DailyItemGetEvent:SetEvent(bannerE,lastTime,onGetClick)
    self.Cfg=ActiveConfig:getActCfg(bannerE.act_key);
    self.lastTime=lastTime;


    self.btn_get:SetOnClickLuaCallback(function ()
        onGetClick()
    end);

    self.btn_tex1.text=bannerE.btn_tex;
    self.btn_tex2.text=bannerE.btn_tex;

    --加载图片，限时信息
    if bannerE.big_img~= nil then
        local sp = LG.AssetMgr.LoadAbSprite("eventbanner_"..bannerE.big_img, bannerE.big_img, "EventBanner")
        if sp then
            self.img_banner.sprite= sp
        end
    end
    
    self:Refesh(lastTime);

    self:Show(true)
end

function DailyItemGetEvent:Show(b)
    self.gameObject:SetActive(b)
    if b then
        
    end
end


--更新行动力补给
function DailyItemGetEvent:UpdateAction( )

    if not GBIns then
        return
    end

    if UnityEngine.Application.isEditor and GBIns.id == 447900004 then
        return
    end

    local lastTime = self.lastTime;
    local sTimeStamp = GBIns:GetServerTime()
    local SeverTime = GBIns:getServerDateStamp()
    local timeZoneD = GBIns.timeZoneD

    local H = 0
    local M = 0
    local leftTime = 0
    local startgetTime = 0
    local endgetTime = 0
    local nextgetTime = 0
    local HNow = tonumber(os.date("%H",SeverTime))
    local isin = false

    local timeArr = {6, 12, 12, 18, 18, 24}


    if HNow >= timeArr[1] and HNow < timeArr[2] then
        isin = true
        startgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=timeArr[1], minute=0, second=0}) - timeZoneD 
        endgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=timeArr[2], minute=0, second=0}) - timeZoneD
        nextgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=timeArr[3], minute=0, second=0}) - timeZoneD
    elseif HNow >= timeArr[3] and HNow < timeArr[4] then
        isin = true
        startgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=timeArr[3], minute=0, second=0}) - timeZoneD
        endgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=timeArr[4], minute=0, second=0}) - timeZoneD
        nextgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=timeArr[5], minute=0, second=0}) - timeZoneD
    elseif HNow >= timeArr[5] and HNow < timeArr[6] then
        isin = true
        startgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=timeArr[5], minute=0, second=0}) - timeZoneD
        endgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=timeArr[6], minute=0, second=0}) - timeZoneD
        nextgetTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
        , hour=24, minute=0, second=0}) - timeZoneD + timeArr[1] * 3600
    end

    if (lastTime < startgetTime or lastTime > endgetTime) and isin then--未领取
        self.btn_get.gameObject:SetActive(true);
        self.btn_notget.gameObject:SetActive(false);
        leftTime = endgetTime - sTimeStamp
        if leftTime > 3600 then
            H = math.floor( leftTime / 3600 )
            M =  math.floor((leftTime - (H * 3600)) / 60)
            self.tex_leftTime.text = string.format( GetUITransTex(10244),tostring(H),tostring(M) ) 
        else
            M = math.floor( leftTime / 60 )
            --local S =  math.floor(leftTime - (M * 60)) --秒
            self.tex_leftTime.text = string.format( GetUITransTex(10548),tostring(M))
        end
    else
        self.btn_get.gameObject:SetActive(false);
        self.btn_notget.gameObject:SetActive(true);
        if HNow >= timeArr[6] then
            leftTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
            , hour=24, minute=0, second=0}) - sTimeStamp + timeArr[1] * 3600  - timeZoneD
        else
            if HNow < timeArr[1] then
                leftTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
                , hour=timeArr[1], minute=0, second=0}) - sTimeStamp  - timeZoneD
            elseif HNow >=timeArr[2] and HNow < timeArr[3] then
                leftTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
                , hour=timeArr[3], minute=0, second=0}) - sTimeStamp  - timeZoneD
            elseif HNow >=timeArr[4] and HNow < timeArr[5] then
                leftTime = os.time({day=os.date("%d",SeverTime), month=os.date("%m",SeverTime), year=os.date("%Y",SeverTime)
                , hour=timeArr[5], minute=0, second=0}) - sTimeStamp  - timeZoneD
            else
                leftTime = nextgetTime - sTimeStamp 
            end


        end 

        if leftTime >= 3600 then
            H = math.floor( leftTime / 3600 )
            M =  math.floor((leftTime - (H * 3600)) / 60)
            self.tex_leftTime.text = string.format( GetUITransTex(10549),tostring(H),tostring(M) ) 
        else
            M = math.floor( leftTime / 60 ) 
            --local S =  math.floor(leftTime - (M * 60)) --秒
            self.tex_leftTime.text =string.format( GetUITransTex(10550),tostring(M) ) 
        end 
    end

end


function DailyItemGetEvent:onUpdate()
    self:UpdateAction( );
end


return DailyItemGetEvent
