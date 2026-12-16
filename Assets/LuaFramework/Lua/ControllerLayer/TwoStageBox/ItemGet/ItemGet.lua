local AsyncUI = require("Utils.AsyncUI")
local ItemGet = {}

ItemGet.__index = ItemGet

local LuaResManager = require("Utils.LuaResManager")
local User = require "Entity.User"

local UpgradeControllerLayer = require "ControllerLayer.UpgradeControllerLayer"
local PveControllerLayer = require "ControllerLayer.PveControllerLayer"
local GachaControllerLayer = require "ControllerLayer.GachaControllerLayer"
local FriendControllerLayer = require "ControllerLayer.FriendControllerLayer"
local GuideControllerLayer = require "ControllerLayer.GuideControllerLayer"
local BagControllerLayer = require "ControllerLayer.BagControllerLayer"
local StoneControllerLayer = require "ControllerLayer.StoneControllerLayer"
local EventControllerLayer = require "ControllerLayer.EventControllerLayer"
local QuestControllerLayer = require "ControllerLayer.QuestControllerLayer"
local DormControllerLayer = import("ControllerLayer.DormControllerLayer")
local ParlorControllerLayer = import("ControllerLayer.ParlorControllerLayer")
local BaseShopControllerLayer = import("ControllerLayer.BaseShopControllerLayer")
local FetterControllerLayer = import("ControllerLayer.FetterControllerLayer")
local InfinityControllerLayer = import("ControllerLayer.InfinityControllerLayer")
local BathroomControllerLayer = import("ControllerLayer.BathroomControllerLayer")
local RealtimePvpController =require "ControllerLayer.RealtimePvpController"

local ParameterDic = require "Config.Parameter"
local Match3Dic = require "Config.Match3Config"
local ItemSourceConfig = require "Config.ItemSourceConfig"
local ActiveConfig = import("Config.ActiveConfig")
local ChapterConfig = import("Config.ChapterConfig")
local StageConfig = require "Config.StageConfig"
local ResaurentControllerLayer = import("ControllerLayer.ResaurentControllerLayer")
local CommandCenter = import("ControllerLayer.NewBase.CommandCenter")

function ItemGet:Init()
    self.open = Util.FindChild(self.transform, "open").gameObject
    self.open:GetComponent("JButton"):SetOnClickLuaCallback(
        function(_jb)
            self:OnJumpClick()
        end
    )
    self.close = Util.FindChild(self.transform, "not").gameObject

    self.cancasGroup = self.gameObject:GetComponent("CanvasGroup")

    self.info = Util.FindChild(self.transform, "info"):GetComponent("Text")

    self.title = Util.FindChild(self.transform, "title"):GetComponent("Text")

    self.jumpBtn = Util.FindChild(self.transform, "JumpBtn").gameObject
end

function ItemGet:SetItem(Transform, _ItemS, finish, onAllfinish, onjump, hidePms)
    local self = {}
    setmetatable(self, ItemGet)
    self.transform = Transform
    self.gameObject = Transform.gameObject
    self.onjump = onjump
    self.finish = finish
    self.onAllfinish = onAllfinish
    self.ISJO = _ItemS
    self.ItemID = _ItemS.itemid
    self.hidePms = hidePms

    self:Init()

    self.info.text = self.ISJO.source_desc

    self:CheckJump()

    return self
end

function ItemGet:CheckJump()
    self.close:SetActive(false)
    self.open:SetActive(true)
    self.jumpBtn:SetActive(true)
    self.cancasGroup.alpha = 1

    if not ItemGet.checkCanJump(self.ISJO) then
        self.close:SetActive(true)
        self.open:SetActive(false)
        self.cancasGroup.alpha = 0.65
        self.title.text = GetUITransTex(10031)
    end

    do
        return
    end
end

function ItemGet.checkCanJump(data)
    if data.source_type == nil or (tonumber(data.source_type) or 0) <= 0 then
        return false
    end

    if data.source_type == 1 then
        --具体的主线关卡
        -- local stageIds = self.ChapterDic:getCfgWithId(data.source_par).StageIds
        local locked = false
        if not GBIns:isStageUnlock(data.source_par) then
            locked = true
        end
        local isOpen = true
        --每日任务关卡
        if data.source_par < 100 then
            if SYSLOCK.dailyAct > GBIns:getLv() then
                isOpen = false
            else
                local stageId = data.source_par
                local stageJo = StageConfig.instance():getCfgWithId(stageId)
                if stageJo then
                    local chapterJo = ChapterConfig.instance():getCfgWithId(stageJo.chapter)
                    if chapterJo then
                        local serverStamp = GBIns:getServerDateStamp()
                        local weekNow = tonumber(os.date("%w", serverStamp))
                        local stages = chapterJo.StageIds
                        if table.indexOf(stages, data.source_par) then
                            if #chapterJo.OpenDays > 0 then
                                if table.indexOf(chapterJo.OpenDays, weekNow) == nil then
                                    isOpen = false
                                end
                            end
                        end
                    end
                end
            end
        end
        if locked or not isOpen then
            return false
        else
            return true
        end
    elseif data.source_type == 2 then
        if SYSLOCK.dailyAct > GBIns:getLv() then
            return false
        end
        --每日行动 不指定id
        if data.source_par == 0 then
            return true
        end

        local chapterJo = ChapterConfig.instance():getCfgWithId(data.source_par)
        local isOpen = false
        if chapterJo then
            local serverStamp = GBIns:getServerDateStamp()
            local weekNow = tonumber(os.date("%w", serverStamp))
            if table.indexOf(chapterJo.OpenDays, weekNow) ~= nil then
                isOpen = true
            end
        end

        --未开启
        return isOpen
    elseif data.source_type == 3 then
        --虚拟演习
        local rescueUnlock = ActiveConfig:getTowerUnlockLevel()
        if (GBIns:getLv() < rescueUnlock or GBIns:getLv() < SYSLOCK["tower"]) then
            return false
        end
    elseif data.source_type == 4 then
        --好友
        -- if SYSLOCK.NRTA > GBIns:getLv() then
        if data.source_par==0 then
          if not GBIns:doesPuppetOpen() then
                return false
          else
            return true
          end
        end
     
        if data.source_par==1 then
            return true
        end
    elseif data.source_type == 5 then
        return true
    elseif data.source_type == 6 then
        return true
    elseif data.source_type == 7 then
        return true
    elseif data.source_type == 8 then
        --图鉴
        if SYSLOCK.friend > GBIns:getLv() then
            return false
        end
    elseif data.source_type == 9 then
        return true
    elseif data.source_type == 10 then
        --主线章节选择(普通)
        if GBIns:getBuildingByBid(102)==nil then
            return false
        end
    elseif data.source_type == 13 then
        --主线章节选择(困难)
        if data.source_par == 0 then
            return true
        end
        if not GBIns:isStageUnlock(data.source_par) then
            return false
        end
    elseif data.source_type == 15 then
        if data.source_par == 0 then
            return true
        end
        local chapterJo = ChapterConfig.instance():getCfgWithId(data.source_par)
        if chapterJo ~= nil then
            local stageIds = chapterJo.StageIds
            if not GBIns:isStageUnlock(stageIds[15]) then
                return false
            end
        else
            return false
        end
    elseif data.source_type == 16 then
        local par = data.source_par
        if par == 1 then
            --基地-宿舍
            if GBIns:getBuildingByBid(103)==nil then
                return false
            end
        elseif par == 2 then
            return true
        elseif par == 3 then
            --基地-委托中心
            if GBIns:getBuildingByBid(106)==nil then
                return false
            end
        elseif par == 4 then
            return true
        elseif par == 5 then
            --会客室
            if GBIns:getBuildingByBid(101)==nil then
                return false
            end
        elseif par == 6 then
            --基地商城
            if GBIns:getBuildingByBid(107)==nil then
                return false
            end
        elseif par == 7 then
            --厨房
            if GBIns:getBuildingByBid(105)==nil then
                return false
            end
        end
    elseif data.source_type == 17 then
    --羁绊
    elseif data.source_type == 18 then
        --无尽关卡
        return GBIns:getLv() >= SYSLOCK.infinity
    end

    return true
end

function ItemGet:OnJumpClick()
    self.onJumpClick(
        self.ISJO,
        function()
            self.onjump(false)
            self.finish(false)
        end,
        function()
            self.finish(true)
        end,
        function()
            self:OnBackHome()
        end
    )
end

function ItemGet.CheckOpen(openday)
    local isOpen = false
    local weekNow = 0;
    local dt = os.date("%A",GBIns:getServerDateStamp())
    
    if dt == "Monday" then
        weekNow = 1;
    elseif dt == "Tuesday" then
        weekNow = 2;
    elseif dt == "Wednesday" then
        weekNow = 3;
    elseif dt == "Thursday" then
        weekNow = 4;
    elseif dt == "Friday" then
        weekNow = 5;
    elseif dt == "Saturday" then
        weekNow = 6;
    elseif dt == "Sunday" then
        weekNow = 0;
    end

    for i,v in ipairs(openday) do
        if v == weekNow then
            isOpen = true;
        end
    end

    return isOpen

end

function ItemGet.onJumpClick(data, beforeJump, onBack, onHomeBack)
    return AsyncUI.run(function()
    local sType = data.source_type
    local sPar = data.source_par
    
    if sType == 1 then
        --具体的主线关卡



        local isOpen=true;
        --每日关卡判断是否开启
        if sPar ~= 0 then
            local sjo=StageConfig.instance():getCfgWithId(sPar)
            if sjo.stype==3 or sjo.stype==4 or sjo.stype==5 or sjo.stype==6 then
                local chapterJo = ChapterConfig.instance():getCfgWithId(sjo.chapter)
                isOpen = ItemGet.CheckOpen(chapterJo.OpenDays);
            end
        end


        if isOpen then
            beforeJump()
            local pcl = AsyncUI.new(PveControllerLayer, getRootPos(), 1, onBack, onHomeBack)
            if sPar == 0 then
                pcl:MakeSelectBattleType(1)
                pcl.pveMenu:OnMainClick()
                pcl:ResetJumpBack()
            else
                pcl:MakeSelectBattleType(1)
                pcl.pveMenu:OnMainClick()

                local sjo=StageConfig.instance():getCfgWithId(sPar)

                local chapterid = sjo.chapter

                
                --local chapterid = tonumber(string.sub(tostring(sPar),1,1))
                pcl:OnChaptClick(chapterid)
                pcl:OnSamallStageClick(sPar)
                pcl:ResetJumpBack()
            end
        else
            PopBox:ShowPopID(20066)
        end
    elseif sType == 2 then
        --每日行动
        if GBIns:getLv() >= SYSLOCK["dailyAct"] then


            local isOpen=true;
            --每日关卡判断是否开启
            if sPar ~= 0 then
                local sjo=StageConfig.instance():getCfgWithId(sPar)
                if sjo.stype==3 or sjo.stype==4 or sjo.stype==5 or sjo.stype==6 then
                    local chapterJo = ChapterConfig.instance():getCfgWithId(sjo.chapter)
                    isOpen = ItemGet.CheckOpen(chapterJo.OpenDays);
                    if not(isOpen) then --未开启
                        isOpen=false;
                    end
                end
            end


            if isOpen then

                beforeJump()
                local pcl = AsyncUI.new(PveControllerLayer, getRootPos(), 1, onBack, onHomeBack)
                if sPar == 0 then
                    pcl:MakeSelectBattleType(1)
                    pcl.pveMenu:OnDailyClick()
                    pcl:ResetJumpBack()
                else
                    pcl:MakeSelectBattleType(1)
                    pcl.pveMenu:OnDailyClick()
                    if sPar==102 or sPar=="102" then
                        pcl:BeforeOnChaptClick(sPar)
                    else
                        pcl:OnChaptClick(sPar)
                    end
                    pcl:ResetJumpBack()
                end
            else
                PopBox:ShowPopID(20066)
            end
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["dailyAct"])))
        end
    elseif sType == 3 then
        --营救行动
        if GBIns:getLv() >= SYSLOCK["tower"] then
            beforeJump()

            local pcl = AsyncUI.new(PveControllerLayer, getRootPos(), 1, onBack, onHomeBack)
            pcl:AfterShowTower()
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["tower"])))
        end
    elseif sType == 4 then
        --虚拟演习
        -- if GBIns:getLv() >= SYSLOCK["NRTA"] then
        if sPar==0 then
            if GBIns:doesPuppetOpen() then
                beforeJump()
                local pcl = AsyncUI.new(PveControllerLayer, getRootPos(), 1, onBack, onHomeBack)
                pcl:MakeSelectBattleType(2)
            else
                -- PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["NRTA"])))
                local StageConfig = import("Config.StageConfig")
                local stageCfg = StageConfig.instance():getCfgWithId(215)
                PopBox:ShowPopTex(string.format(GetUITransTex(11068), stageCfg.title .. " " .. stageCfg.name))
            end
        end

        if sPar ==1  then
            beforeJump()
            local pcl = AsyncUI.new(RealtimePvpController, getRootPos(), onBack, onHomeBack)
            --pcl:MakeSelectBattleType(2)
        end
 
    elseif sType == 5 then
        --扭蛋
        beforeJump()
        local pcl = AsyncUI.new(GachaControllerLayer, getRootPos(), onBack, onHomeBack)
    elseif sType == 6 then
        --通感者者页签
        AsyncUI.new(UpgradeControllerLayer, getRootPos(), onBack, onHomeBack, nil, function(layer)
            beforeJump()
            layer:MakeSelect(sPar)
        end)
    elseif sType == 7 then
        --商城
        beforeJump()
        --local layer = import("ControllerLayer.NewShopControllerLayer")
        local layer = import("ControllerLayer.ShopControllerLayer") 
        local pcl = AsyncUI.new(layer, getRootPos(), onBack, onHomeBack)
        pcl:MakeSelect(sPar)
    elseif sType == 8 then
        --好友
        if GBIns:getLv() >= SYSLOCK["friend"] then
            local pcl = AsyncUI.new(FriendControllerLayer, getRootPos(), onBack, onHomeBack, beforeJump)
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["friend"])))
        end
    elseif sType == 9 then
        --任务
        beforeJump()
        local pcl = AsyncUI.new(QuestControllerLayer, getRootPos(), onBack, onHomeBack)
    elseif sType == 10 then
        --图鉴
        if GBIns:getLv() >= SYSLOCK["guide"] then
            beforeJump()
            local pcl = AsyncUI.new(GuideControllerLayer, getRootPos(), onBack, onHomeBack)
            pcl:MakeSelect(sPar)
        else
            PopBox:ShowPopTex(string.format(GetUITransTex(10551), tostring(SYSLOCK["guide"])))
        end
    elseif sType == 11 then
        --背包
        beforeJump()
        local pcl = AsyncUI.new(BagControllerLayer, getRootPos(), onBack, onHomeBack)
        pcl:MakeSelect(sPar)
    elseif sType == 12 then
        --活动页面
        beforeJump()
        if EventControllerLayer.checkActive(nil) then
            local pcl = AsyncUI.new(EventControllerLayer, getRootPos(), sPar, onBack, onHomeBack)
        end
    elseif sType == 13 then
        --主线章节选择(普通)
        beforeJump()
        local pcl = AsyncUI.new(PveControllerLayer, getRootPos(), 1, onBack, onHomeBack)
        if sPar == 0 then
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:ResetJumpBack()
        else
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:OnChaptClick(sPar)
            -- pcl:ShowHard(false)
            pcl:ResetJumpBack()
        end
    elseif sType == 14 then
        --子程式
        beforeJump()
        local pcl = AsyncUI.new(StoneControllerLayer, getRootPos(), onBack, onHomeBack)
    elseif sType == 15 then
        --主线章节选择(困难)
        beforeJump()
        local pcl = AsyncUI.new(PveControllerLayer, getRootPos(), 1, onBack, onHomeBack)
        if sPar == 0 then
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:ResetJumpBack()
        else
            pcl:MakeSelectBattleType(1)
            pcl.pveMenu:OnMainClick()
            pcl:OnChaptClick(sPar)
            pcl:ShowHard(true)
            pcl:ResetJumpBack()
        end
    elseif sType == 16 then
        --基地
        if sPar == 1 then
            --宿舍
            beforeJump()
            local dcl = AsyncUI.new(DormControllerLayer, getRootPos(), onBack, onHomeBack)
        elseif sPar == 2 then
            --浴室
            GBIns:getRoomList(AsyncUI.action(function( )
                beforeJump()
                AsyncUI.new(BathroomControllerLayer, getRootPos(), onBack, onHomeBack)
            end, true, false) , function (  )
                -- logError("拉取浴室信息失败");
            end )
        elseif sPar == 3 then
            --委托中心
            local func = AsyncUI.action(function()
                beforeJump()
                local EntrustControllerLayer = import("ControllerLayer.EntrustControllerLayer")
                local ecl = AsyncUI.new(EntrustControllerLayer, getRootPos(), onBack, onHomeBack)
            end, true, false)
            if GBIns.entrustList == nil then
                GBIns:getEntrustData(
                    func,
                    function()
                    end
                )
            else
                func()
            end
        elseif sPar == 4 then
            --资料库
        elseif sPar == 5 then
            --会客室
            beforeJump()
            local cl = AsyncUI.new(CommandCenter, GBIns.id, getRootPos(), onBack, onHomeBack)
        elseif sPar == 6 then
            --基地商城
            -- [[
            beforeJump()

            --local layer = import("ControllerLayer.NewShopControllerLayer")
            local layer = import("ControllerLayer.ShopControllerLayer")
            local cl = AsyncUI.new(layer, getRootPos(), onBack, onHomeBack, nil, 24)

        -- ]]
        elseif sPar == 7 then
            beforeJump()
            local cl = AsyncUI.new(ResaurentControllerLayer, getRootPos(), onBack, onHomeBack)
        end
    elseif sType == 17 then
        beforeJump()
        local cl = AsyncUI.new(FetterControllerLayer, getRootPos(), onBack, onHomeBack)
        if sPar == 1 then
            cl:ShowFetter()
        elseif sPar == 2 then
            cl:ShowPower()
        end
    elseif sType == 18 then
        beforeJump()
        local cl = AsyncUI.new(InfinityControllerLayer, getRootPos(), onBack, onHomeBack, beforeJump)
    end

    end)
end

function ItemGet:OnBackHome()
    self.gameObject:SetActive(false)
    self:onAllfinish()
end

function ItemGet:SetOpen(opStr)
    local isOpen = false
    local weekNow = 0
    local dt = tostring(LG.NetMgr.ServerDT.DayOfWeek)

    if dt == "Monday" then
        weekNow = 1
    elseif dt == "Tuesday" then
        weekNow = 2
    elseif dt == "Wednesday" then
        weekNow = 3
    elseif dt == "Thursday" then
        weekNow = 4
    elseif dt == "Friday" then
        weekNow = 5
    elseif dt == "Saturday" then
        weekNow = 6
    elseif dt == "Sunday" then
        weekNow = 0
    end

    local opStrs = string.split(opStr, "|")
    for k, v in pairs(opStrs) do
        if tonumber(v) == weekNow then
            isOpen = true
        end
    end

    return isOpen
end

return ItemGet
