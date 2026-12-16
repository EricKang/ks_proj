local AsyncUI = require("Utils.AsyncUI")
local FinishBoxLayer = {
    isInited = false
}

FinishBoxLayer.__index = FinishBoxLayer;

local LuaResManager = require("Utils.LuaResManager");
local ItemDic = require "Config.ItemDic"
local QuestJoDic = require "Config.QuestConfig"
local ActiveConfig = import("Config.ActiveConfig")
local GBLua = require("Entity.GBLua")
FinishBox = nil;

function FinishBoxLayer.instance()
    if FinishBoxLayer.__instance == nil then
        FinishBoxLayer.__instance = FinishBoxLayer:New(GameObject.Find("GB/GBCVS").transform)
        FinishBox = FinishBoxLayer.__instance;
    end

    return FinishBoxLayer.__instance
end

function FinishBoxLayer:New(parentTransform, onloadcomplete)
    local self = {}
    setmetatable(self, FinishBoxLayer)
    self.parentTransform = parentTransform
    self._uiClass = FinishBoxLayer
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.FinishBoxLayer", AsyncUI.pack(parentTransform), onloadcomplete)
end

function FinishBoxLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/FinishBox"
    }, oncomplete)
end

function FinishBoxLayer:afterpreload(parentTransform)
    if self.isInited then
        return
    end
    self.isInited = true


    self.queue = {}


    LuaResManager:loadRes("TwoStage",'FinishBox'  ,AsyncUI.action(function ( _prefab )
    	local _go = newObject(_prefab);
        self.gameObject = _go;
        self.transform = _go.transform;
        _go.transform:SetParent(parentTransform);
        _go.transform.localScale = Vector3.one
        _go.transform.localPosition = Vector3(-450,200,0)
    end, true, false));

    local tr=self.transform;
    self.content = self.transform:Find("Text"):GetComponent("Text")
    self.anim = self.gameObject:GetComponent("Animator")

    self.gameObject:SetActive(false);
    self:openMe()

    return self

end

function FinishBoxLayer:ShowContent(Quests,index)
    if self.state == 0 then
        for k, v in pairs(Quests) do
            table.insert(self.queue, v)
        end
        return
    end

    local quset = GBIns:getQuestWithId(Quests[index]) or {}
    local QJO = QuestJoDic.instance():getCfgWithId(quset.qid)
    if QJO == nil then
        --新兵考核
        local noviceQuest = ActiveConfig:getXinbingQuestCfg(101)
        if noviceQuest then
            QJO = noviceQuest[quset.qid];--活动任务配置
        else
            
        end
        if QJO == nil then
           
            --新兵考核2
            local noviceQuest2 = ActiveConfig:getXinbingQuestCfg(102)
            if noviceQuest2 then
                QJO = noviceQuest2[quset.qid];--活动任务配置
            end 
        end

        if QJO == nil then
            -- 调查任务
            local inv = ActiveConfig:getInvestigateCfg()
            if inv then
                local invQuests = inv.quests
                for k, v in pairs(invQuests) do
                    if v.cid == quset.qid then
                        QJO = v
                        break
                    end
                end
            end
        end

        if QJO == nil then
            --周常任务
            local act = ActiveConfig.expWeekQuestCfg
            if act then
                for k, v in pairs(act.quests) do
                    if tonumber(quset.qid) == tonumber(v.cid) then
                        QJO = v
                        break
                    end
                end
            end

            local act = ActiveConfig.goldWeekQuestCfg
            if act then
                for k, v in pairs(act.quests) do
                    if tonumber(quset.qid) == tonumber(v.cid) then
                        QJO = v
                        break
                    end
                end
            end
        end
    end

    if QJO == nil then
        return
    end

    --没达到成长任务的等级
    --[[
    if QJO.type == 13 and GBIns:getLv() < SYSLOCK["lvupQuest"]  then
        return
    end
    ]]


    self.content.text = QJO.name;
    
    self.gameObject:SetActive(true);

    self.anim:SetInteger("state", 1)
    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.anim.enabled = true
            end, true, false)
        )
    ):Play() 
    self.transform:DOScaleZ(1,0):SetDelay(2):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:Hide()
                index = index + 1
                if Quests[index] ~= nil then
                    self:ShowContent(Quests,index)
                end
            end, true, false)
        )
    );
end

function FinishBoxLayer:Show(_tex)
    self.content.text = _tex;
    
    self.gameObject:SetActive(true);

    self.anim:SetInteger("state", 1)
    self.anim.enabled = false
    self.anim:Update(0)
    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
        funcToTweenAction(
            AsyncUI.action(function()
                self.anim.enabled = true
            end, true, false)
        )
    ):Play() 
    self.transform:DOScaleZ(1,0):SetDelay(2):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self:Hide()
            end, true, false)
        )
    );
end

function FinishBoxLayer:openMe()
    self.state = 1
    if #self.queue > 0 then
        local list = CloneTable(self.queue)
        self:ShowContent(list, 1)
    end

    self.queue = {}
end

function FinishBoxLayer:closeMe( )
    self.state = 0
end

function FinishBoxLayer:Hide()
    self.gameObject:SetActive(false)
end

AsyncUI.install(FinishBoxLayer, "ControllerLayer.TwoStageBox.FinishBoxLayer", 2, true)
return FinishBoxLayer