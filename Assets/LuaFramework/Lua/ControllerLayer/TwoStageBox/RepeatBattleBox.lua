local AsyncUI = require("Utils.AsyncUI")
local RepeatBattleBox = {}

RepeatBattleBox.__index = RepeatBattleBox

local StageConfig = import("Config.StageConfig")
local GBLua = import("Entity.GBLua")
local BattleData = import("Scenes/BattleScene/BattleData")
local EventDispatcher = require("Common.EventDispatcher")
local LuaResManager = require("Utils.LuaResManager")
local ItemDic = import("Config.ItemDic")
local TeamLvupAnimLayer = require("ControllerLayer.TeamLvupAnimLayer")
function RepeatBattleBox:New(stageId, chapterid, inBattle, onStart, isClean, onloadcomplete)
    local self = {}
    setmetatable(self, RepeatBattleBox)
    self.stageId = stageId
    self.chapterid = chapterid
    self.inBattle = inBattle
    self.onStart = onStart
    self.isClean = isClean
    self._uiClass = RepeatBattleBox
    return AsyncUI.begin(self, "ControllerLayer.TwoStageBox.RepeatBattleBox", AsyncUI.pack(stageId, chapterid, inBattle, onStart, isClean), onloadcomplete)
end

function RepeatBattleBox:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/TwoStage/RepeatBattleBox"
    }, oncomplete)
end

function RepeatBattleBox:afterpreload(stageId, chapterid, inBattle, onStart, isClean)


    self.inBattle = inBattle
    self.onStart = onStart or nil

    self.onfinish=nil;

    LuaResManager:loadRes(
        "TwoStage",
        "RepeatBattleBox",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(GameObject.Find("GB/GBCVS").transform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3(0, 0, 0)
        end, true, false)
    )

    self.chapterId=1;
    if chapterid~= nil then
        self.chapterId=chapterid;
    end

    self:init()

    self:Show(true, stageId)
    -- self:Show(false)
    return self

end

function RepeatBattleBox:init()
    self.repeatCount = 0

    local content = self.transform:Find("content")
    content:Find("add"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onChangeClick(1)
        end, true, false)
    )
    content:Find("del"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onChangeClick(-1)
        end, true, false)
    )
    self.txtCount = content:Find("count"):GetComponent("Text")

    self.txtUse = content:Find("base/useNum"):GetComponent("Text")
    self.txtOwn = content:Find("base/ownNum"):GetComponent("Text")

    self.btnInit = content:Find("btnInit"):GetComponent("JButton")
    self.btnInit:SetOnClickLuaCallback(AsyncUI.action(function()
        self.slider.value = 1
        self.repeatCount = 1
    end, true, false))

    self.btnStart = content:Find("btnStart"):GetComponent("JButton")
    self.btnStart:SetOnClickLuaCallback(handler(self, self.startBattle))
    self.rect_start =content:Find("btnStart"):GetComponent("RectTransform")

    self.btnSkip = content:Find("btnSkip"):GetComponent("JButton")
    self.btnSkip:SetOnClickLuaCallback(handler(self, self.skipBattle))
    self.rect_skip =content:Find("btnSkip"):GetComponent("RectTransform")
    self.skip_cant=content:Find("btnSkip/cant").gameObject

    self.skip_icon=content:Find("sweep/Itembg/phyIcon"):GetComponent("Image")
    self.skip_Use=content:Find("sweep/useNum"):GetComponent("Text")
    self.skip_Own = content:Find("sweep/ownNum"):GetComponent("Text")


    self.rect_base=content:Find("base"):GetComponent("RectTransform")
    self.rect_sweep=content:Find("sweep"):GetComponent("RectTransform")


    self.slider = content:Find("Slider"):GetComponent("Slider")
    registerSliderChangeFunc(self.slider, handler(self, self.onSliderChange))

    local img = content:Find("base/Itembg/phyIcon"):GetComponent("Image")
    local phyCfg = ItemDic.instance():getItemCfgWithId(4)
    img.sprite = DD.SkillAtlas[phyCfg.icon]

    self.it_name1=phyCfg.name;


    self.transform:Find("cover"):GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:onCancelClick()
        end, true, false)
    )

    
end

--设置是否有扫荡按钮
function RepeatBattleBox:setBtn()
    if self.inBattle or GBIns:getStageSweep(self.stageId)==0 or isJPChannel() then
        self.btnSkip.gameObject:SetActive(false);
        self.rect_sweep.gameObject:SetActive(false);
        
        self.rect_start.anchoredPosition = Vector2(0,-283);
        self.rect_base.anchoredPosition = Vector2(0,-133.2);
    else
        self.btnSkip.gameObject:SetActive(true);
        self.rect_sweep.gameObject:SetActive(true);

        self.rect_start.anchoredPosition = Vector2(-186,-283);
        self.rect_skip.anchoredPosition = Vector2(186,-283);

        self.rect_base.anchoredPosition = Vector2(-197,-133.2);
        self.rect_sweep.anchoredPosition = Vector2(197,-133.2);

        --设置icon
        local itemId=151;
        local Cfg = ItemDic.instance():getItemCfgWithId(itemId)
        self.skip_icon.sprite = DD.SkillAtlas[Cfg.icon]
        self.it_name2=Cfg.name;
        --设置数量
        self.haveNum=GBIns:getItemCountById(itemId);
        self:updateSkipCount();

    end
end

--
function RepeatBattleBox:updateSkipCount()
    if self.haveNum ~= nil then
       
        if self.repeatCount>self.haveNum then
            self.skip_cant:SetActive(true);
            self.skip_Use.text=string.format( "<color=#FF0000>%s</color>",self.repeatCount )
        else
            self.skip_cant:SetActive(false);
            self.skip_Use.text=string.format( "<color=#ffffff>%s</color>",self.repeatCount )
        end
        self.skip_Own.text=self.haveNum 
    end
end

--扫荡
function RepeatBattleBox:skipBattle()
    if self.repeatCount>self.haveNum then
        PopBox:ShowPopID(20240);
    else

        local txt=string.format(GetUITransTex(11258),self.cost*self.repeatCount,self.it_name1,self.repeatCount,self.it_name2)
        PopTalkBox:ShowContentTex(
            "确认",
            txt,
            AsyncUI.action(function()
                --开始扫荡
                local oldLv=GBIns.lv
                GBIns:handleWannaSweep(GBIns.cur_team,self.stageId,self.repeatCount,
                AsyncUI.action(function(obj)
                    
                    
                    local ob={};
                    ob.items=obj.items;
                    --升级
                    if obj.lv > oldLv then --升级了

                        local team_lvupdata = {
                            lv = obj.lv,
                            exp = obj.exp,
                            oldlv = oldLv,
                            oldexp = obj.oldexp,
                            physic_old = obj.org_physic,
                            physic = obj.new_physic
                        }

                        self.transform.localPosition=Vector3(100000,0,0);
                        AsyncUI.new(TeamLvupAnimLayer, self.parentTransform, team_lvupdata, AsyncUI.action(function()
                                self.transform.localPosition=Vector3(0,0,0);
                                EventDispatcher.instance():dispatchEvent("ShowRewards",ob);
                            end, true, false))
                    else
                        EventDispatcher.instance():dispatchEvent("ShowRewards",ob);
                    end

                    


                    self:initMe();
                    
                
                end, true, false),
                AsyncUI.action(function()
                    logError("扫荡失败")
                end, true, false) )
            end, true, false)
        )


    end
end

function RepeatBattleBox:onCancelClick()
    self:Show(false)
end

function RepeatBattleBox:onChangeClick(num)
    if (self.repeatCount + num) > 0 and (self.repeatCount + num) <= self.max then
        self.repeatCount = self.repeatCount + num
        self.slider.value = self.repeatCount
        if self.repeatCount > 0 then
            self.btnStart.enabled = true
        else
            self.btnStart.enabled = false
        end
        self:updateSkipCount();
    end
end

function RepeatBattleBox:startBattle()
    if self.repeatCount > 0 then
        BattleData.repeatCount = self.repeatCount
        BattleData.repeatMax = self.repeatCount

        if self.inBattle then
            if self.onStart then
                self.onStart()
            end
        else


            local txt=string.format(GetUITransTex(11257),self.cost*self.repeatCount,self.it_name1)
            PopTalkBox:ShowContentTex(
                "确认",
                txt,
                AsyncUI.action(function()
                    local isclean = GBIns:getCleanRepeat()
                    if isclean then
                        GBIns:startBattle(
                            GBIns.cur_team,
                            self.stageId,
                           
                            AsyncUI.action(function(data)
                                BattleSceneFrom = "pvecontroller" .. "|" .. self.stageId.. "|" .. self.chapterId
                                BattleData.pms = data
                                SwitchToScene("BattleScene") --跳转到战斗场景
                            end, true, false),
                            AsyncUI.action(function()
                            end, true, false),
                            nil,nil,
                            1
                        )
                    else
                        GBIns:startBattle(
                            GBIns.cur_team,
                            self.stageId,
                            AsyncUI.action(function(data)
                                BattleSceneFrom = "pvecontroller" .. "|" .. self.stageId.. "|" .. self.chapterId
                                BattleData.pms = data
                                SwitchToScene("BattleScene") --跳转到战斗场景
                            end, true, false),
                            AsyncUI.action(function()
                            end, true, false)
                            ,nil,nil
                            ,0
                        )
        
                    end
                    self:Show(false)
                end, true, false)
            )



           
        end

        
    end
end

function RepeatBattleBox:Show(b, stageId)
    self.gameObject:SetActive(b)
    if b then
        self.stageId = stageId
        self:initMe()
    else
        if self.onfinish~= nil then
            self.onfinish();
            self.onfinish=nil;
        end
        destroy(self.gameObject)
    end
    enableUICameraBlur(b)
end

function RepeatBattleBox:OnFinish(onfinish)
    self.onfinish=onfinish;
end

function RepeatBattleBox:initMe()
    self.cost = GBIns:getStageCost(self.stageId)
    self:getMax()

    self.repeatCount = 1
    self.txtCount.text = self.repeatCount

    self.slider.value = 1
    self.slider.maxValue = self.max
    if self.max == 1 then
        self.slider.minValue = 0
    else
        self.slider.minValue = 1
    end

    local stamina = GBIns:getPhysic()
    -- local leftCost = self.cost - math.floor(self.cost * 0.2)
    -- if self.inBattle then
    --     stamina = stamina - leftCost
    -- end
    self.txtUse.text = self.cost
    self.txtOwn.text = stamina

    if self.repeatCount > 0 then
        self.btnStart.enabled = true
    else
        self.btnStart.enabled = false
    end
    self:setBtn();
end

function RepeatBattleBox:getMax()
    local stamina = GBIns:getPhysic()
    local leftCost = self.cost - math.floor(self.cost * 0.2)
    if self.inBattle then
        stamina = stamina - leftCost
    end
    self.max = math.floor(stamina / self.cost)

    --临时
    -- self.max = 1

    local restrict = GBIns:getStageLeftCount(self.stageId)
    if restrict ~= nil then
        if restrict < self.max then
            self.max = restrict
        end
    end

    if self.max>99 then
        self.max=99;
    end
end

function RepeatBattleBox:quitRepeation()
    self.repeatCount = 0
end

function RepeatBattleBox:onDestroy()
    -- if self.listener ~= nil then
    --     EventDispatcher.instance():removeEvent(self.listener.ename, self.listener.el)
    -- end
end

function RepeatBattleBox:onSliderChange(v)
    local count = v
    self.repeatCount = count
    self.txtUse.text = self.repeatCount * self.cost
    self.txtCount.text = self.repeatCount
    self:updateSkipCount();
end


AsyncUI.install(RepeatBattleBox, "ControllerLayer.TwoStageBox.RepeatBattleBox", 6, true)
return RepeatBattleBox
