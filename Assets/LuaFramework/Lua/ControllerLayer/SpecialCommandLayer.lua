local AsyncUI = require("Utils.AsyncUI")
local SpecialCommandLayer = {}

SpecialCommandLayer.__index = SpecialCommandLayer

local LuaResManager = require("Utils.LuaResManager")
local QuestItem = import(".SpecialCommand.SpecialCommandQuest")
local ActiveConfig = import("Config.ActiveConfig")
local MenuTagItem = import(".MenuTag.MenuTagItem")
local UnitConfig = import("Config.UnitConfig")
local EventDispatcher = import("Common.EventDispatcher")

local SpecialCmdItem = import(".SpecialCommand.SpecialCmdItem")
local PurchaseConfig = import("Config.PurchaseConfig")
local SkinConfig = import("Config.SkinConfig")

function SpecialCommandLayer:New(parentTransform, onfinished, onAllfinish, defaultIndex, onloadcomplete)
    local self = {}
    setmetatable(self, SpecialCommandLayer)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    self.defaultIndex = defaultIndex
    self._uiClass = SpecialCommandLayer
    return AsyncUI.begin(self, "ControllerLayer.SpecialCommandLayer", AsyncUI.pack(parentTransform, onfinished, onAllfinish, defaultIndex), onloadcomplete)
end

function SpecialCommandLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Inquiry/SpecialCommand"
    }, oncomplete)
end

function SpecialCommandLayer:afterpreload(parentTransform, onfinished, onAllfinish, defaultIndex)


    self.onfinished = onfinished
    self.onAllfinish = onAllfinish
    if defaultIndex == nil then
        defaultIndex = 1
    end

    LuaResManager:loadRes(
        "Inquiry",
        "SpecialCommand",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            -- copyBlackBorder(self.transform)
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            local ld = _go:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

    --返回
    local backBtn =
        Util.FindChild(self.transform, "backBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onBackBtnClick()
        end, true, false)
    )

    --rule
    Util.FindChild(self.transform, "ruleBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onRuleBtnClick()
        end, true, false)
    )



    self.eventTime = self.transform:Find("info/time"):GetComponent("Text");
    self.skinName = self.transform:Find("info/name"):GetComponent("Text")
    self.roleRoot = self.transform:Find("roleRoot")

    self.MenuTags={}

    --左边的页签
    self.go_rewards = self.transform:Find("Rewards").gameObject
    self.go_quest = self.transform:Find("Quest").gameObject
    self.go_rewards:SetActive(true)
    self.go_quest:SetActive(false)

    --活跃奖励
    self.rewardBtn = self.transform:Find("btns/Mask/List/Btn1")
    local tag1 = MenuTagItem:SetItem(self.rewardBtn.gameObject)
    table.insert(self.MenuTags, tag1)
    self.rewardBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(1)
        end, true, false)
    )
    self.slider=self.transform:Find("Rewards/Scroll View/Viewport/Slider"):GetComponent("Slider");
    self.rect_slider= self.slider:GetComponent("RectTransform");

    self.rewardItems={}
    self.go_rewardItem=self.transform:Find("Rewards/Scroll View/Viewport/Slider/lines/line").gameObject
    self.go_rewardItem:SetActive(false);

    self.sliderTex=self.transform:Find("Rewards/progressNum"):GetComponent("Text");


    self.gainAllBtn2 = self.transform:Find("Rewards/btnGetAll")
    self.gainAllBtn2:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onGainAllRewardBtnClick()
        end, true, false)
    )
    self.redPoint_reward=self.transform:Find("btns/Mask/List/Btn1/redpoint").gameObject

    --指令任务
    self.get_ps=self.transform:Find("Quest/ps").gameObject
    self.get_ps:SetActive(false);

    self.go_questItem = self.transform:Find("Quest/QuestList/Mask/List/QuestItem").gameObject
    self.go_questItem:SetActive(false)
    self.questItems = {}
    self.questBtn = self.transform:Find("btns/Mask/List/Btn2")
    local tag2 = MenuTagItem:SetItem(self.questBtn.gameObject)
    table.insert(self.MenuTags, tag2)
    self.questBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:MakeSelect(2)
        end, true, false)
    )
    self.gainAllBtn = self.transform:Find("Quest/btnGetAll")
    self.gainAllBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onGainAllBtnClick()
        end, true, false)
    )
    self.redPoint_quest=self.transform:Find("btns/Mask/List/Btn2/redpoint").gameObject

    self.slider2=self.transform:Find("Quest/progress/Slider"):GetComponent("Slider");
    self.sliderTex2=self.transform:Find("Quest/progress/num"):GetComponent("Text");


    --是否购买了这个通行证
    self.go_BuyBtn=self.transform:Find("Rewards/buyBtn").gameObject;
    self.go_BuyBtn.transform:Find("btn"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnBuyClick();
        end, true, false)
    )
    self.buyMoney=self.transform:Find("Rewards/buyBtn/btn/money"):GetComponent("Text");
    
    self.refresh_handler = EventDispatcher.instance():addEvent("onPayRefeshUI", handler(self, self.RefeshRewards))

    self.selectedIndex = 1
    self.selectedTag = 1

    self:Init()

    self.eventHandlers = {}

    table.insert(self.eventHandlers, EventDispatcher.instance():addEvent("onSigleQuestChange", handler(self, self.onSigleQuestChange)))

    self:Show(true)
    self:MakeSelect(defaultIndex)

    return self

end


function SpecialCommandLayer:onRuleBtnClick()
    TutoInfoBox:ShowMultiTutoImg2({"command1", "command2", "command3"}, nil)
end

--点击购买通行证
function SpecialCommandLayer:OnBuyClick()

    


    PopTalkBox:ShowContentTex("","是否购买特殊指令",AsyncUI.action(function (  )
        GBIns:buyRMBItem(
            self.stockId,
            AsyncUI.action(function()
            end, true, false)
        )
    end, true, false))


end

function SpecialCommandLayer:onSigleQuestChange()
    self:RefeshQuest()
end

function SpecialCommandLayer:MakeSelect(index)
    for k, v in pairs(self.MenuTags) do
        v:MakeSelected(false)
    end

    self.selectedIndex = index

    self.MenuTags[index]:MakeSelected(true)

    if index == 1 then
        self:onRewardsBtnClick()
    elseif index == 2 then
        self:onDanganBtnClick()
    end
end

--点击调查任务
function SpecialCommandLayer:onRewardsBtnClick()
    self.go_rewards:SetActive(true)
    self.go_quest:SetActive(false)
    self:RefeshRewards();
end


--点击调查档案
function SpecialCommandLayer:onDanganBtnClick()
    self.go_quest:SetActive(true)
    self.go_rewards:SetActive(false)
end

--播放特效
function SpecialCommandLayer:PlayPs()
    self.get_ps:SetActive(false);
    self.get_ps:SetActive(true);
    self.transform:DOScaleZ(1, 0):SetDelay(1):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.get_ps:SetActive(false);
            end, true, false)
        )
    )
end

--点击一键领取
function SpecialCommandLayer:onGainAllBtnClick()
    local canComplete = false
    local list = self:getQuestList()
    for k, v in pairs(list) do
        if v.gbQuest.state == 1 then
            canComplete = true
            break
        end
    end

    if not canComplete then
        PopBox:ShowPopID(20185)
        return
    end

    GBIns:completeAllQuest(
        21,
        AsyncUI.action(function(obj)
            self:RefeshQuest()

            --播放特效
            self:PlayPs()


            PopRewardBox:ShowPopItems(
                obj,
                AsyncUI.action(function()
                end, true, false)
            )
        end, true, false),
        AsyncUI.action(function()
        end, true, false)
    )
end
--点击一键领取奖励
function SpecialCommandLayer:onGainAllRewardBtnClick()

    --判断红点
    local canComplete = GBIns:SpecialCommandRewardRedpoint()

    if not canComplete then
        PopBox:ShowPopID(20243)
        return
    end

    --点击领取
    self:GetReward(nil,nil)
end

function SpecialCommandLayer:GetReward(rew_id,idx)
    GBIns:getProgressRewards(rew_id,idx,AsyncUI.action(function (  )
        self:RefeshRewards()
    end, true, false) , AsyncUI.action(function (  )
        
    end, true, false) )
end

function SpecialCommandLayer:Init()
    local huodong = ActiveConfig.specialCommander
    self.NowHuoDong = huodong
    --活动表

    --活跃奖励
    local rewardNum=#huodong.rewards;
    self.rect_slider.sizeDelta = Vector2((rewardNum)*148,20);--148一格


    self.pay_itemid=huodong.pay_itemid;
    self.itemId=huodong.currency[1];
    self.maxNum=huodong.rewards[rewardNum].goal_val;
    self.stockId=huodong.stock_id;

    local pv = PurchaseConfig.instance():getItemCfgWithId(self.stockId)
    self.buyMoney.text=CASHTAG .. pv.cost_pay


    local endTime =huodong.endTime
    local d2 = endTime-GBIns:GetServerTime()
    self.eventTime.text =getTimeCommonStr2(d2);

    local skinCfg = SkinConfig.instance():getCfgBySkinId(huodong.skinId)
    if skinCfg then
        self.skinName.text = skinCfg.name
    else
        self.skinName.text = ""
    end

    self:refeshBar();


    for i=1,rewardNum do
        local go=newObject(self.go_rewardItem);
        go:SetActive(true);
        go.transform:SetParent(self.go_rewardItem.transform.parent);
        go.transform.localScale=Vector3(1,1,1)
        go.transform.localPosition=Vector3(0,0,0)
        local sci=SpecialCmdItem:New(go.transform,huodong.rewards[i],AsyncUI.action(function ( rew_id )
            --点击领取
            self:GetReward(rew_id,1)
        end, true, false),AsyncUI.action(function (rew_id  )
            --点击领取
            self:GetReward(rew_id,2)
        end, true, false));
        table.insert( self.rewardItems,sci)
    end

    --指令任务
    --@region
    local list = self:getQuestList()
    for i, item in ipairs(list) do
        local cfg = item.cfg
        local gbQuest = item.gbQuest
        local _go = newObject(self.go_questItem)
        _go:SetActive(true)
        _go.transform:SetParent(self.go_questItem.transform.parent)
        _go.transform.localPosition = Vector3(0, 0, 0)
        _go.transform.localScale = Vector3(1, 1, 1)
        local questItem = QuestItem:New(_go, handler(self,AsyncUI.action(function (  )
            self:PlayPs()
            self:RefeshQuest();
        end, true, false)))
        
        questItem:SetItem(gbQuest, cfg)
        table.insert(self.questItems, questItem)
    end
    --@endregion
    

    self:RefeshRewards()
    self:RefeshQuest()
end

function SpecialCommandLayer:refeshBar()
    
    local num=GBIns:getItemCountById(self.itemId);

    if num>self.maxNum then
        num=self.maxNum
    end

    self.sliderTex.text=""..num.."/"..self.maxNum;
    self.slider.value=num/self.maxNum

    self.sliderTex2.text=""..num.."/"..self.maxNum;
    self.slider2.value=num/self.maxNum

end

function SpecialCommandLayer:getQuestList()
    local list = {}
    local questCfgs = self.NowHuoDong.quests
    for i, cfg in ipairs(questCfgs) do
        local needAdd=true
        local item = {}
        local gbQuest = GBIns:getQuestWithQid(cfg.cid)
        if gbQuest == nil then
            if GBIns:isQuestFinished(cfg.cid) then
                gbQuest = {
                    id = cfg.cid,
                    qid = cfg.cid,
                    num = 1,
                    state = 2
                }
            else
                gbQuest = {
                    id = cfg.cid,
                    qid = cfg.cid,
                    num = 0,
                    state = 0
                }
            end
        end

        if not (cfg.show_cond==0 or cfg.show_cond==nil or cfg.show_cond=="") then
            if not GBIns:isQuestFinished(tonumber(cfg.show_cond)) then
                needAdd = false
            end
        end

        if needAdd then
            item.cfg = cfg
            item.gbQuest = gbQuest
            table.insert(list, item)
        end
    end

    table.sort(
        list,
        AsyncUI.action(function(a, b)
            local getPriority = AsyncUI.action(function(state)
                if state == 0 then
                    return 1
                elseif state == 1 then
                    return 0
                else
                    return 2
                end
            end, true, false)

            local aPrio = getPriority(a.gbQuest.state)
            local bPrio = getPriority(b.gbQuest.state)
            return aPrio < bPrio
        end, true, false)
    )

    return list
end

--刷新奖励
function SpecialCommandLayer:RefeshRewards()

    local rews=GBIns.progress_rews;

    local valNow=GBIns:getItemCountById(self.itemId);

    for i=1,#self.rewardItems do
        self.rewardItems[i]:ResetItem(valNow);
    end


    for i=1,#rews do
        for j=1,#self.rewardItems do
            if self.rewardItems[j].id== rews[i].rew_id then
                self.rewardItems[j]:RefeshItem(rews[i]);
            end
        end
    end

    --查看是否购买了通行证
    local num=GBIns:getItemCountById(self.pay_itemid);
    self.go_BuyBtn:SetActive(num==0);

    self.redPoint_reward:SetActive(GBIns:SpecialCommandRewardRedpoint());

    self:refeshBar()

end

--刷新成就
function SpecialCommandLayer:RefeshQuest()
    local list = self:getQuestList()
    for i, qi in ipairs(self.questItems) do
        local item = list[i]
        if item then
            local questJo = item.cfg
            local gbQuest = item.gbQuest
            local qi = self.questItems[i]
            qi:SetItem(gbQuest, questJo)
        else
            qi.gameObject:SetActive(false)
        end
    end

    self.redPoint_quest:SetActive(GBIns:SpecialCommandQuestRedpoint());
    self.redPoint_reward:SetActive(GBIns:SpecialCommandRewardRedpoint());

    self:refeshBar();
end


function SpecialCommandLayer:Show(bool)
    enableUICameraBlur(bool)
    if bool and not ActiveConfig:isActiveOpen(ActiveEnum.SC) then
        print("活动暂未开放")
        return
    end

    self.gameObject:SetActive(bool)
    if bool then
        local invRule = UnityEngine.PlayerPrefs.GetInt("SpecialCommand")
        if invRule == 0 then
            self:onRuleBtnClick()
            UnityEngine.PlayerPrefs.SetInt("SpecialCommand", 1)
        end     

        --返回键注册
        DD:AddBackBtn(
            AsyncUI.action(function()
                self:onBackBtnClick()
            end, true, false)
        )
        
        self:loadSkin(ActiveConfig.specialCommander.skinStr)
    else
         --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function SpecialCommandLayer:loadSkin(id)
    --加载角色spine
    if id then
        local gotemp = newSpine("skill", id)
        if gotemp ~= nil then
            self.go_spine = gotemp
            self.go_spine.transform:SetParent(self.roleRoot)
            --self.go_spine.transform:GetComponent("RectTransform").anchoredPosition = Vector3(655,65,0)
            self.go_spine.transform.localPosition = Vector3(206,286,0)
            self.go_spine.transform.localScale = Vector3(0.64, 0.64, 1)
            self.go_spine:SetActive(true)
        end
        gotemp = nil
    end
end

function SpecialCommandLayer:onBackBtnClick()
    self:Show(false)
    if self.go_spine ~= nil then
        destroy(self.go_spine)
    end
    self:ClearGC()
    destroy(self.gameObject)
    self:onfinished()
end


function SpecialCommandLayer:ClearGC()
end



function SpecialCommandLayer:onDestroy()
    EventDispatcher.instance():removeEvent("onPayRefeshUI", self.refresh_handler)
    for i, v in ipairs(self.eventHandlers) do
        EventDispatcher.instance():removeEvent(v.ename, v.el)
    end
end




AsyncUI.install(SpecialCommandLayer, "ControllerLayer.SpecialCommandLayer", 5, true)
return SpecialCommandLayer
