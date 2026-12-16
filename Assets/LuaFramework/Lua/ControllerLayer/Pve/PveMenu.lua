local PveMenu = {}

PveMenu.__index = PveMenu

local ActiveConfig = import("Config.ActiveConfig")
local ChapterDic = require "Config.ChapterConfig"
local StageDic = require "Config.StageConfig"

function PveMenu:New(tr, showMain, showDaily,showInfinity, showTower)
    local self = {}
    setmetatable(self, PveMenu)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.showMain = showMain
    self.showDaily = showDaily
    self.showTower = showTower
    self.showInfinity = showInfinity


    --主线
    self.redpoint = tr:Find("pveBtn1/redPoint")
    
    self.btn_main = tr:Find("pveBtn1"):GetComponent("JButton")
    self.btn_main:SetOnClickLuaCallback(
        function()
            self:OnMainClick()
        end
    )

    --每日
    self.btn_daliy = tr:Find("pveBtn2"):GetComponent("JButton")
    self.btn_daliy:SetOnClickLuaCallback(
        function()
            self:OnDailyClick()
        end
    )
    SystemLock:New(self.btn_daliy.transform:Find("sysLock"), "dailyAct", self.btn_daliy)


    --营救行动
    self.btnTower = tr:Find("pveBtn3"):GetComponent("JButton")
    self.btnTower:SetOnClickLuaCallback(
        function()
            self:OnTowerClick()
        end
    )
    SystemLock:New(self.btnTower.transform:Find("sysLock"), "tower", self.btnTower)



    --无尽关卡
    self.btnInfinity = tr:Find("pveBtn5"):GetComponent("JButton")
    self.btnInfinity:SetOnClickLuaCallback(
        function()
            self:OnInfinityClick()
        end
    )
    SystemLock:New(self.btnInfinity.transform:Find("sysLock"), "infinity", self.btnInfinity)

    self.redpoint_infinity=self.btnInfinity.transform:Find("redPoint").gameObject;
    self.redpoint_infinity:SetActive(false)

    


--[[


    self.isOpenEvent=false;
    self.btn_event = tr:Find("pveBtn3"):GetComponent("JButton")
    self.btn_event:SetOnClickLuaCallback(
        function()
            self:OnEventClick()
        end
    )

    self.isOpenBoss=false;
    self.btn_boss = tr:Find("pveBtn4"):GetComponent("JButton")
    self.btn_boss:SetOnClickLuaCallback(
        function()
            self:OnBossClick()
        end
    )
    SystemLock:New(self.btn_boss.transform:Find("sysLock"), "boss", self.btn_boss)

    self.eventTime=tr:Find("pveBtn3/EventTime"):GetComponent("Text");
    self.eventTime.text=""
    self.bossTime=tr:Find("pveBtn4/EventTime"):GetComponent("Text");
    self.bossTime.text=""

    self.eventClosed=tr:Find("pveBtn3/Closed").gameObject;
    self.eventClosed:SetActive(true);
    self.bossClosed=tr:Find("pveBtn4/Closed").gameObject;
    self.bossClosed:SetActive(true);

    if ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        self.eventClosed:SetActive(false);
        self.isOpenEvent=true;
        self.btn_event.gameObject:SetActive(true)
        self.btn_boss.gameObject:SetActive(false)

        local eventCfg= ActiveConfig.investigate;
        local startTime = ActiveConfig:getStartTime(eventCfg)
        local endTime = ActiveConfig:getEndTime(eventCfg)
        if tonumber(startTime) == 0 or tonumber(endTime) == 0 then
            self.eventTime.text = ""
        else
            local d1 = timeStampToDay(startTime , ".")
            local d2 = timeStampToDay(endTime, ".")
            self.eventTime.text =GetUITransTex(10708)..": " ..d1 .. " - " .. d2;
        end

    end
    if ActiveConfig.checkBossOpen() then
        self.bossClosed:SetActive(false);
        self.isOpenBoss=true;
        self.btn_event.gameObject:SetActive(false)
        self.btn_boss.gameObject:SetActive(true)

        local bossCfg= ActiveConfig.Cfgs.boss_cfg;
        local startTime = ActiveConfig:getStartTime(bossCfg)
        local endTime = ActiveConfig:getEndTime(bossCfg)
        if tonumber(startTime) == 0 or tonumber(endTime) == 0 then
            self.bossTime.text = ""
        else
            local d1 = timeStampToDay(startTime , ".")
            local d2 = timeStampToDay(endTime, ".")
            self.bossTime.text =GetUITransTex(10708)..": " ..d1 .. " - " .. d2;
        end

    end
    

]]


    self:Show(false)
    --self:IsHaveReward()
    return self
end

function PveMenu:Show(b)
    self.gameObject:SetActive(b)
    self:IsHaveReward()
    if b then
        
        if GBIns:getLv() >= SYSLOCK["infinity"] then
            --境界试炼
            self.redpoint_infinity:SetActive(GBIns:checkInfinityPersonalReward() or GBIns:checkInfinityServerReward())
        end
    end
end


--无尽关卡
function PveMenu:OnInfinityClick()
    self:Show(false)
    self.showInfinity()
end

--主线关卡
function PveMenu:OnMainClick()
    self:Show(false)
    self.showMain()
end

--每日关卡
function PveMenu:OnDailyClick()
    self:Show(false)
    self.showDaily()
end

--爬塔
function PveMenu:OnTowerClick()
    self.showTower()
end


function PveMenu:OnBossClick()
    if not self.isOpenBoss then       
        PopBox:ShowPopID(20070)
        return
    end

    if not ActiveConfig.checkBossOpen() then
        PopBox:ShowPopID(20070)
        return
    end
    -- self:Show(false)
    self.showBoss()
end

function PveMenu:OnEventClick()

    if not self.isOpenEvent then
        PopBox:ShowPopID(20070)
        return
    end

    if not ActiveConfig:isActiveOpen(ActiveEnum.INV) then
        PopBox:ShowPopID(20070)
        return
    end
    -- self:Show(false)
    self.showEvent()
    
end

--检测章节箱子是否被领取
function PveMenu:IsHaveReward()
    self.redpoint.gameObject:SetActive(false)
    if ActiveConfig.getAllReward() then
        self.redpoint.gameObject:SetActive(true)
    else
        self.redpoint.gameObject:SetActive(false)
    end
end

return PveMenu
