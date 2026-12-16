local TowerDetailPanel = {
    towerItems = {},
    XOffSet = 150,
    StageId = 0
}

TowerDetailPanel.__index = TowerDetailPanel
local GConfig = require("Config.data.GameConfig")
local Rescue = import("Config.data.Rescue")
local TowerItem = import(".TowerItem")
local FloorPos = import(".FloorPos")
local TowerElementSelectPanel = import(".TowerElementSelectPanel")
local PveHeroItem = import("ControllerLayer.Pve.PveHeroItem")
local UnitConfig = import("Config.UnitConfig")
local StageCondItem = import("ControllerLayer.Pve.StageCondItem")
local StageConfig = import("Config.StageConfig")
local StageCondConfig = import("Config.StageCondConfig")
local BattleData = import("Scenes/BattleScene/BattleData")
local ItemDic = require "Config.ItemDic"
local ActiveConfig = import("Config.ActiveConfig")
function TowerDetailPanel:New(tr, onAllFinish, towerController)
    local self = {}
    setmetatable(self, TowerDetailPanel)

    self.transform = tr
    self.gameObject = tr.gameObject

    self.onAllFinish = onAllFinish
    self.towerController = towerController

    self:decoratorFunc()

    self.tws = {}


    self.tr_tower = self.transform:Find("Floors")
    self.tr_info = self.transform:Find("RightInfo")
    self.tr_info.gameObject:SetActive(false)
    self.tr_bottom = self.transform:Find("Bottoms")

    self.Fpos = self.tr_tower:Find("Mask/List")
    --#region 关卡信息

    self.cond1 = StageCondItem:New(self.transform:Find("RightInfo/achieve1"))
    self.cond2 = StageCondItem:New(self.transform:Find("RightInfo/achieve2"))

    self.tex_recomend = self.transform:Find("RightInfo/recomend"):GetComponent("Text")
    self.tex_stageInfo = self.transform:Find("RightInfo/info"):GetComponent("Text")
    self.tex_teamName = self.transform:Find("RightInfo/teamName"):GetComponent("Text")
    self.teamBtn = self.transform:Find("RightInfo/teamBtn"):GetComponent("JButton")
    self.teamBtn:SetOnClickLuaCallback(handler(self, self.OnTeamClick))
    self.startBtn = self.transform:Find("RightInfo/startBtn"):GetComponent("JButton")
    self.startBtn:SetOnClickLuaCallback(handler(self, self.OnStartClick))
    self.sdBtn = self.transform:Find("RightInfo/sdBtn"):GetComponent("JButton")
    self.sdBtn:SetOnClickLuaCallback(handler(self, self.OnSDClick))

    self.heros = {}
    self.enemys = {}

    for i = 1, 10 do
        local pi1 = self.transform:Find(string.format("RightInfo/Enemys/e%d", i))
        local tb1 = PveHeroItem:New(pi1)
        table.insert(self.enemys, tb1)
    end

    for i = 0, 3 do
        local pi2 = self.transform:Find(string.format("RightInfo/teams/h%d", i))
        local tb2 = PveHeroItem:New(pi2)
        table.insert(self.heros, tb2)
    end

    self.btn_info = self.tr_info:Find("btn"):GetComponent("JButton")
    self.btn_info:SetOnClickLuaCallback(handler(self, self.OnHideInfoClick))

    self.BtnBack = self.transform:Find("title/backBtn"):GetComponent("JButton")
    self.BtnBack:SetOnClickLuaCallback(handler(self, self.onBackClick))

    self.BtnbackHome = self.transform:Find("title/backHome"):GetComponent("JButton")
    self.BtnbackHome:SetOnClickLuaCallback(handler(self, self.OnBackHomeClick))


    self.BtnBuff = self.transform:Find("Bottoms/BuffBtn"):GetComponent("JButton")
    self.BtnBuff:SetOnClickLuaCallback(handler(self, self.OnShowBuffClick))

    self.BtnGift = self.transform:Find("Bottoms/GiftBtn"):GetComponent("JButton")
    self.BtnGift:SetOnClickLuaCallback(handler(self, self.onGiftClick))

    self.BtnTeam = self.transform:Find("Bottoms/TeamBtn"):GetComponent("JButton")
    self.BtnTeam:SetOnClickLuaCallback(handler(self, self.OnTeamClick))

    self.towerElementSelectPanel =TowerElementSelectPanel:New(self.transform:Find("ElementSelectPanel"),function (  )
        self:RefeshTowers();
    end)



    self.go_lock_resetBtn=self.transform:Find("Bottoms/ResetBtn/lock").gameObject
    self.transform:Find("Bottoms/ResetBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        handler(self, self.OnResetTowerClick)
    )

    self.go_lock_recoverBtn=self.transform:Find("Bottoms/RecoverBtn/lock").gameObject
    self.transform:Find("Bottoms/RecoverBtn"):GetComponent("JButton"):SetOnClickLuaCallback(
        handler(self, self.OnRecoverTowerClick)
    )

    self.go_lock_resetBtn:SetActive(false);
    self.go_lock_recoverBtn:SetActive(false);

    self.tex_time = self.transform:Find("Tops/time"):GetComponent("Text")
    self.tex_left = self.transform:Find("Tops/left"):GetComponent("Text")
    self.tex_floor = self.transform:Find("Tops/floor"):GetComponent("Text")
    self.tex_icon = self.transform:Find("Tops/icon/t"):GetComponent("Text")

    self.BtnInfo = self.transform:Find("Bottoms/RuleBtn"):GetComponent("JButton")
    self.BtnInfo:SetOnClickLuaCallback(handler(self, self.OnClickInfo))
    self.BtnCloseInfo = self.transform:Find("Info"):GetComponent("JButton")
    self.BtnCloseInfo:SetOnClickLuaCallback(handler(self, self.OnClickHideInfo))
    self.go_info = self.transform:Find("Info").gameObject
    self.go_info:SetActive(false)
    self.tex_info = self.transform:Find("Info/desc"):GetComponent("Text")

    self.money = self.transform:Find("Tops/icon/icon"):GetComponent("Image")


    self.trr= self.transform:Find("Floors/Mask/List");
    FloorPos:New(self.transform:Find("bg"),self.trr,-1088,0.32,0.6);
    FloorPos:New(self.transform:Find("bg1"),self.trr,1486,0.5,0.4);
    FloorPos:New(self.transform:Find("bg2"),self.trr,558,0.6,0.2);
    FloorPos:New(self.transform:Find("bg3"),self.trr,80.3,1,-1.3);

    self:CreateTowers()


    --重置相关
    --self.max_reset= string.split( Rescue.reset_rule, "|")[2];
    self.max_reset=1
    self.reset_cost=JS2Items(Rescue.reset_cost);

    if isENChannel() then
        if getCurrentLan() == "English" then
            self.tr_BtnBuff = self.transform:Find("Bottoms/BuffBtn")
            self.tr_BtnReset = self.transform:Find("Bottoms/ResetBtn")
            self.tr_BtnTeam = self.transform:Find("Bottoms/TeamBtn")
            self.tr_BtnBuff.transform.localPosition = Vector3(self.tr_BtnBuff.transform.localPosition.x+30,self.tr_BtnBuff.transform.localPosition.y,0)
            self.tr_BtnReset.transform.localPosition = Vector3(self.tr_BtnReset.transform.localPosition.x+30,self.tr_BtnReset.transform.localPosition.y,0)
            self.tr_BtnTeam.transform.localPosition = Vector3(self.tr_BtnTeam.transform.localPosition.x+50,self.tr_BtnTeam.transform.localPosition.y,0)
        end
    end

    --#endregion
    return self
end

function TowerDetailPanel:OnResetTowerClick()
    if GBIns:getTowerResetAttributeLeft() <= 0 then
        PopBox:ShowPopID(20043)
        return
    end


    --每日重置属性
    local onsuccess = function()
        self:RefeshTowers()
        self:RefeshBattleTeam()
        self:ShowInfo(false)
    end

    local onfaild = function()
    end


    PopTalkBox:ShowContent(10064,
        function()
            -- body
            GBIns:resetTowerAttribute(onsuccess, onfaild)
        end
    )

    

end

function TowerDetailPanel:OnRecoverTowerClick()
    if GBIns:getTowerResetLeft() <= 0 then
        PopBox:ShowPopID(20043)
        return
    end


    --每日重置
    PopTalkBox:ShowContent(10065,
        function()
            -- body
            self:AfterResetTowerClick()
        end
    )




    --[[


    local resetTime=self.max_reset-GBIns:getTowerResetLeft();
    local Item = self.reset_cost[resetTime + 1];
    local IT = ItemDic.instance():getItemCfgWithId(Item.id)

    if GBIns:isItemEnough(Item.id, Item.count) then
        PopTalkBox:ShowContentWithIdAndItemifno4(10041, Item.count,IT.name,"","",function()
            self:AfterResetTowerClick();
        end)
    end

    ]]


end

function TowerDetailPanel:AfterResetTowerClick()
    local onsuccess = function()
        self:RefeshTowers()
        self:RefeshBattleTeam()
        self:ShowInfo(false)
    end

    local onfaild = function()
    end

    GBIns:resetTower(onsuccess, onfaild)
end

function TowerDetailPanel:decoratorFunc()
    self.onGiftClick = decorator(ActiveConfig.shopTimeCheck, handler(self, self.OnGiftClick))
    local tempFunc = decorator(self.towerController.onBackCheck, handler(self, self.OnBackClick))
    self.onBackClick = function()
        self:Show(false)

        tempFunc()
    end
end

function TowerDetailPanel:CreateTowers()
    local go_t = self.transform:Find("Floors/Mask/List/TowerItem_top").gameObject
    local go_m = self.transform:Find("Floors/Mask/List/TowerItem_mid").gameObject
    local go_b = self.transform:Find("Floors/Mask/List/TowerItem_bottom").gameObject

    self.towerItems = {}
    local MaxCount = Rescue.floor_height
    for i = MaxCount, 1, -1 do
        local rsj = Rescue.rescue_stage[i]
        local go = nil
        if i == MaxCount then
            go = newObject(go_t)
        else
            go = newObject(go_m)
        end

        go.transform:SetParent(go_t.transform.parent)
        go.transform.localPosition = Vector3(0, 0, 0)
        go.transform.localScale = Vector3(1, 1, 1)

        local isMid=true;
        if i==MaxCount then
            isMid=false;
        end

        local ti = TowerItem:New(go.transform, self.towerController,isMid)
        ti:InitTower(rsj)
        table.insert(self.towerItems, ti)
    end

    local go2 = newObject(go_b)
    go2.transform:SetParent(go_t.transform.parent)
    go2.transform.localPosition = Vector3(0, 0, 0)
    go2.transform.localScale = Vector3(1, 1, 1)

    go_t.gameObject:SetActive(false)
    go_m.gameObject:SetActive(false)
    go_b.gameObject:SetActive(false)


    self.go_btn_start=go2.transform:Find("TbInfo1").gameObject;
    self.go_btn_start:GetComponent("JButton"):SetOnClickLuaCallback(function (  )
        self.towerElementSelectPanel:Show(true);
    end)
end

function TowerDetailPanel:OnClickHideInfo()
        --删除一个返回键
        DD:DelOneBackBtn()
    self.go_info:SetActive(false)
end

function TowerDetailPanel:OnClickInfo()
                --返回键注册
                DD:AddBackBtn(function (  )
                    self:OnClickHideInfo();
                end);
    self.go_info:SetActive(true)
    self.tex_info.text = Rescue.rule_desc
end

function TowerDetailPanel:OnGiftClick()
    self.towerController:ShowGift(false, function()
        self:Show(false)
    end)
end

function TowerDetailPanel:OnShowBuffClick()
    local buffC = {}

    local towerBuff = GBIns:getTowerBuff()
    for i, bt in ipairs(towerBuff) do
        if buffC["" .. bt] ~= nil then
            buffC["" .. bt] = buffC["" .. bt] + 1
        else
            buffC["" .. bt] = 1
        end
    end
    PopTalkBox:ShowSelectedBuff(buffC)
end

function TowerDetailPanel:OnBackHomeClick()
    --删除所有返回键
    DD:EmptyBackBtn()
    if self.onAllFinish then
        self.onAllFinish()
    end
end

function TowerDetailPanel:OnBackClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self.towerController:onBackClick()
end

function TowerDetailPanel:OnHideInfoClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    self:ShowInfo(false)
end

function TowerDetailPanel:ShowInfo(b)
    for i, v in ipairs(self.tws) do
        v:Kill()
    end

    self.tws = {}

    local tw = nil
    self.tr_info.gameObject:SetActive(b)
    if b then
        self.btn_info.gameObject:SetActive(true)

        tw = self.tr_info.transform:DOLocalMoveX(0, 0.2)
        table.insert(self.tws, tw)

        tw = self.tr_tower.transform:DOLocalMoveX(-158, 0.2)
        table.insert(self.tws, tw)

        tw = self.tr_bottom.transform:DOLocalMoveY(220, 0.2)
        table.insert(self.tws, tw)

        local f = 150
        local endF = 150 + 100
        -- tw = DG.Tweening.DOTween.To()
        self.XOffSet = endF
    else
        self.btn_info.gameObject:SetActive(false)

        tw = self.tr_info.transform:DOLocalMoveX(600, 0.2)
        table.insert(self.tws, tw)

        tw = self.tr_tower.transform:DOLocalMoveX(-58, 0.2)
        table.insert(self.tws, tw)

        tw = self.tr_bottom.transform:DOLocalMoveY(329, 0.2)
        table.insert(self.tws, tw)

        local f = 150 + 100
        local endF = 150
        -- tw = DG.Tweening.DOTween.To()
        self.XOffSet = endF
    end
end

function TowerDetailPanel:SetStageInfo(stageId)
    self.sdBtn.gameObject:SetActive(GBIns:getTowerLevel() < (GBIns:getTowerLastLevel()-Rescue.back_floor))
    self.sdBtn.gameObject:SetActive(false)--扫荡暂时全不关闭


    self.StageId = stageId
    local stage = StageConfig.instance():getCfgWithId(stageId)
    self.tex_stageInfo = stage.desc

    local st = GBIns:getStageWithSId(stageId)

    if st then
        --[[
        if #stage.WinRewards>0 then
            self.cond1:SetCond(st.cond1 > 0, stage.WinRewards, StageCondConfig.instance():getCfgWithID(stage.win_cond))
            self.cond2:SetCond(st.cond2 > 0, stage.Cond1Rewards, StageCondConfig.instance():getCfgWithID(stage.cond1))
        else
            self.cond1.gameObject:SetActive(true);
            self.cond1:SetCond(st.cond1 > 0, stage.WinRewards, StageCondConfig.instance():getCfgWithID(stage.win_cond))
            self.cond2.gameObject:SetActive(false);
        end
        ]]

        self.cond1:SetCond(st.cond1 > 0, stage.WinRewards, StageCondConfig.instance():getCfgWithID(stage.win_cond))
        self.cond2:SetCond(st.cond2 > 0, stage.Cond1Rewards, StageCondConfig.instance():getCfgWithID(stage.cond1))
    else
        self.cond1:SetCond(false, stage.WinRewards, StageCondConfig.instance():getCfgWithID(stage.win_cond))
        self.cond2:SetCond(false, stage.Cond1Rewards, StageCondConfig.instance():getCfgWithID(stage.cond1))
        --[[
        if #stage.WinRewards>0 then
            self.cond1:SetCond(false, stage.WinRewards, StageCondConfig.instance():getCfgWithID(stage.win_cond))
            self.cond2:SetCond(false, stage.Cond1Rewards, StageCondConfig.instance():getCfgWithID(stage.cond1))
        else
            self.cond1.gameObject:SetActive(true);
            self.cond1:SetCond(st.cond1 > 0, stage.WinRewards, StageCondConfig.instance():getCfgWithID(stage.win_cond))
            self.cond2.gameObject:SetActive(false);
        end
        ]]

    end

    self:RefeshBattleTeam()

    for i, v in ipairs(self.enemys) do
        v.gameObject:SetActive(false)
    end




    local count = #stage.Npc

    local index = 1
    for i = 1, count do
        

        local heroJo = UnitConfig.instance():getCfgWithId(stage.Npc[i])
        if heroJo.isBlock == nil or heroJo.isBlock == 0 then
            self.enemys[index].gameObject:SetActive(true)
            if stage.npc_lv == 255 then
                self.enemys[index]:Refesh(heroJo, GBIns:getLv(), heroJo.skin)
            else
                self.enemys[index]:Refesh(heroJo, stage.npc_lv, heroJo.skin)
            end

            self.enemys[index]:SetElement(GBIns.tower.attribute);--强转属性

            index = index + 1

            if index >10 then
                break
            end
        end
    end

    if stage.npc_lv == 255 then
        self.tex_recomend.text =  GetUITransTex(10368).." LV-" .. GBIns:getLv()
    else
        self.tex_recomend.text = GetUITransTex(10368).." LV-" .. stage.npc_lv
    end

    -- if GBIns
end

function TowerDetailPanel:OnSDClick()
    if not self:IsInitTeam() then
        self:OnTeamClick()
        return
    end

    GBIns:handleWannaSweep(10,self.StageId,
        function(data)
            
            self:ResetUI();
            
        
        end,
        function()
            logError("扫荡失败")
        end
    )

end

function TowerDetailPanel:IsInitTeam()
    local isInitTeam = false
    local towerTeam = GBIns:getTowerTeam()
    for i = 1, 4 do
        local h = towerTeam[i]
        if h ~= nil and h ~= 0 and h ~= -1 then
            return true
        end
    end
    return isInitTeam
end

function TowerDetailPanel:OnStartClick()
    if not self:IsInitTeam() then
        self:OnTeamClick()
        return
    end

    if self.StageId == 0 then
        return
    end
    GBIns:startBattle(
        10,
        self.StageId,
        function(data)
            -- body
            BattleSceneFrom = "pvecontroller" .. "|" .. self.StageId
            BattleData.pms = data
            SwitchToScene("BattleScene") --跳转到战斗场景
        end,
        function()
            -- body
        end
    )
end

function TowerDetailPanel:OnTeamClick()

    --[[
    if GBIns:isTowerReady() then
        self.towerController:ShowTeamChange()
    else
        self.towerController:ShowTeamSelect()
    end
    ]]


    self.towerController:ShowTeamChange()
end

function TowerDetailPanel:Show(b)
    self.gameObject:SetActive(b)

    if b then
        self:ResetUI()
    end
end

function TowerDetailPanel:ResetUI()
    for i, v in ipairs(self.tws) do
        v:Kill()
    end
    self.tws = {}

    self.tr_tower.transform.localPosition = Vector3(-58, -75, 0)
    self.tr_info.transform.localPosition = Vector3(600, 0, 0)
    self.tr_bottom.transform.localPosition = Vector3(0, 329, 0)

    self.btn_info.gameObject:SetActive(false)

    self:RefeshTowers()
    self.go_info:SetActive(false)
end

function TowerDetailPanel:RefeshTowers()
    self.Fpos.localPosition = Vector3(0, -359 - GBIns:getTowerLevel() * 99, 0)
    --if self.Fpos.localPosition.y < -5244 then
    --    self.Fpos.localPosition = Vector3(0, -5244, 0)
    --end


    --下次时间
    local beginTime=dateToTimeStamp(GConfig.tower_reset_start) - GBIns.timeZoneD;
    local serverTime=GBIns:GetServerTime();
    local endtime=beginTime;
    while endtime<serverTime do
        endtime=endtime+1209600;--2周
    end
    local leftTime=endtime-serverTime;
    self.tex_time.text=GetUITransTex(11217) ..getTimeCommonStr4(leftTime)



    -- self.tex_left.text = "本日剩余刷新次数"..string.format("%d/<color=#D5F10B>%d</color>", GBIns:getTowerResetLeft(), self.max_reset)
    self:RefeshIcons()


    --按钮锁住
    self.go_lock_resetBtn:SetActive(GBIns:getTowerResetAttributeLeft() <= 0);
    self.go_lock_recoverBtn:SetActive(GBIns:getTowerResetLeft() <= 0);

    if GBIns.tower.attribute==0 then
        self.go_btn_start:SetActive(true);
        for i, v in ipairs(self.towerItems) do
            v:Hide( )
        end
        self.tex_floor.text ="";

        do return end
    end
    self.go_btn_start:SetActive(false);




    for i, v in ipairs(self.towerItems) do
        v:SetTower()
    end

    if GBIns:getTowerLevel() == Rescue.floor_height then
        self.tex_floor.text = GetUITransTex(10403)..string.format("%d/<color=#D5F10B>%d</color>", GBIns:getTowerLevel(), Rescue.floor_height)
    else
        self.tex_floor.text = GetUITransTex(10403)..string.format("%d/<color=#D5F10B>%d</color>", GBIns:getTowerLevel() + 1, Rescue.floor_height)
    end




end

function TowerDetailPanel:RefeshIcons()
    self.tex_icon.text = GBIns:getRescueCoin()
    self.money.sprite = DD.SkillAtlas["yingjiubuji"]
end

function TowerDetailPanel:RefeshBattleTeam()
    local team = GBIns:getTowerTeam()

    for i, v in ipairs(self.heros) do
        v:Refesh(nil, nil)
    end
    local idx = GBIns.cur_team

    self.tex_teamName.text=GBIns.teamnames[idx]
    

    -- local towerHeros = GBIns:getTowerHeros()

    for i = 1, 4 do
        if team[i] ~= -1 and team[i] ~= 0 and team[i] ~= nil then
            local h = GBIns:getHeroWithHeroId(team[i])
            if h ~= nil and h.towerHP > 0 then
                local heroJo = UnitConfig.instance():getCfgWithId(h.hid)
                self.heros[i]:Refesh(heroJo, h.lv)
            end
        end
    end
end

return TowerDetailPanel
