local BattleSetting = {}
BattleSetting.__index = BattleSetting

local StageConfig = import("Config.StageConfig")
local StageCondConfig = import("Config.StageCondConfig")
local BattleCondItem = import(".BattleCondItem")
local VoiceComponent = import("Common.VoiceComponent")
local Relation2Config = import("Config.Relation2Config")
local SkillConfig = import("Config.SkillConfig")
local BuffConfig = import("Config.BuffConfig")
local GuildConfig = import("Config.GuildConfig")
local BattleData = import("Scenes/BattleScene/BattleData")
function BattleSetting:New(bs, _go, onSurrender, afterSaveSetting, onShow)
    -- body
    local self = {}
    setmetatable(self, BattleSetting)

    self.onSurrender = onSurrender
    self.afterSaveSetting = afterSaveSetting
    self.gameObject = _go
    self.onShow = onShow
    local tr = _go.transform
    self.transform = tr

    self.btn_back = self.transform:Find("bot/backBtn"):GetComponent("JButton")
    self.btn_back:SetOnClickLuaCallback(handler(self, self.OnBackClick))
    self.backTxt = self.transform:Find("bot/backBtn/title"):GetComponent("Text")

    if bs.isAsynPVP then
        self.backTxt.text = GetUITransTex(10775)
    else
        self.backTxt.text = GetUITransTex(10395)
    end

    self.btn_cancel = self.transform:Find("bot/cancelBtn"):GetComponent("JButton")
    self.btn_cancel:SetOnClickLuaCallback(handler(self, self.OnCancelClick))

    self.btn_again = self.transform:Find("bot/againBtn"):GetComponent("JButton")
    self.btn_again:SetOnClickLuaCallback(handler(self, self.OnRestartClick))



    self.btn_close = self.transform:Find("white"):GetComponent("JButton")
    self.btn_close:SetOnClickLuaCallback(handler(self, self.OnCloseClick))

    local trs = {}
    trs.sl_all = self.transform:Find("content/L/Mask/List/bg/Slider0"):GetComponent("Slider")
    trs.sl_bgm = self.transform:Find("content/L/Mask/List/bg/Slider1"):GetComponent("Slider")
    trs.sl_se = self.transform:Find("content/L/Mask/List/bg/Slider2"):GetComponent("Slider")
    trs.sl_cv = self.transform:Find("content/L/Mask/List/bg/Slider3"):GetComponent("Slider")

    trs.tx_all = self.transform:Find("content/L/Mask/List/bg/num0"):GetComponent("Text")
    trs.tx_bgm = self.transform:Find("content/L/Mask/List/bg/num1"):GetComponent("Text")
    trs.tx_se = self.transform:Find("content/L/Mask/List/bg/num2"):GetComponent("Text")
    trs.tx_cv = self.transform:Find("content/L/Mask/List/bg/num3"):GetComponent("Text")

    self.voiceComponent = VoiceComponent:New(trs)

    self.slEmoji = self.transform:Find("content/L/Mask/List/bg/Slider4"):GetComponent("Slider")
    self.txEmoji = self.transform:Find("content/L/Mask/List/bg/num4"):GetComponent("Text")
    registerSliderChangeFunc(self.slEmoji, handler(self, self.onEmojiSliderChange))
    local alpha = UnityEngine.PlayerPrefs.GetInt("PVP_EMOJI_ALPHA",100) 
    self.slEmoji.value = alpha/100
    self.txEmoji.text = alpha

    self.tx_weather = self.transform:Find("content/R/Mask/List/tianqi/bg/info"):GetComponent("Text")

    self.tx_shili1 = self.transform:Find("content/R/Mask/List/shili/tex1"):GetComponent("Text")
    self.tx_shili2 = self.transform:Find("content/R/Mask/List/shili/tex2"):GetComponent("Text")
    self.tx_shili3 = self.transform:Find("content/R/Mask/List/shili/tex3"):GetComponent("Text")
    self.tx_shili4 = self.transform:Find("content/R/Mask/List/shili/tex4"):GetComponent("Text")

    self.shilis = {}
    table.insert(self.shilis, self.tx_shili1)
    table.insert(self.shilis, self.tx_shili2)
    table.insert(self.shilis, self.tx_shili3)
    table.insert(self.shilis, self.tx_shili4)

    self.condItems = {}
    local bci = nil
    local tr = nil
    for i = 1, 3 do
        tr = self.transform:Find("content/R/Mask/List/pass" .. i)
        bci = BattleCondItem:New(tr)
        table.insert(self.condItems, bci)
    end

    self.shilinums = {0, 0, 0, 0}

    --工会
    self.guildNode = self.transform:Find("content/R/Mask/List/guild").gameObject
    self.tx_guild1 = self.transform:Find("content/R/Mask/List/guild/tex1"):GetComponent("Text")
    self.tx_guild2 = self.transform:Find("content/R/Mask/List/guild/tex2"):GetComponent("Text")
    self.tx_guild3 = self.transform:Find("content/R/Mask/List/guild/tex3"):GetComponent("Text")
    self.tx_guild4 = self.transform:Find("content/R/Mask/List/guild/tex4"):GetComponent("Text")

    self.guilds = {}

    table.insert(self.guilds, self.tx_guild1)
    table.insert(self.guilds, self.tx_guild2)
    table.insert(self.guilds, self.tx_guild3)
    table.insert(self.guilds, self.tx_guild4)
    self.guildnums = {0, 0, 0, 0}

    self.t_round = self.transform:Find("Round/t1"):GetComponent("Text")
    self.t_roundMax = self.transform:Find("Round/t2"):GetComponent("Text")

    self.guideCheckGo = self.transform:Find("guideToggle/Background/Checkmark").gameObject
    local guideState = UnityEngine.PlayerPrefs.GetInt("AIGUIDENOTI", 1)
    self.guideCheckGo:SetActive(guideState == 1)
    self.guideToggle = self.transform:Find("guideToggle"):GetComponent("JButton")
    self.guideToggle:SetOnClickLuaCallback(
        function()
            self:onGuideToggleClick()
        end
    )

    self.battleScene = bs


    if self.battleScene.isPVP or self.battleScene.isAsynPVP or self.battleScene.isTuto then
        self.btn_again.gameObject:SetActive(false);
    end

    self.gameObject:SetActive(false)

    return self
end

function BattleSetting:destruct()
    self.battleScene = nil
    table.clearDic(self.guilds)
end

function BattleSetting:OnRestartClick()
    if self.battleScene.teamLvupLayer ~= nil then
        self.battleScene.teamLvupLayer:onBackClick()
        self.battleScene.teamLvupLayer = nil
    end
    local StageId = self.battleScene.battleLogic.stageID
    if self.battleScene.isTuto then
        local tutoStage = {
            s10 = 1,
            s11 = 3,
            s12 = 4
        }
        BattleData.pms = {}
        BattleData.pms.isTuto = true --教程关卡
        BattleData.pms.tuto_stage = StageId
        BattleData.pms.from_forcetuto = false
        BattleData.pms.seed = 222
        SwitchToScene("BattleScene")
    else
        local isClean = 0
        if GBIns:isClean() then
            isClean = 1
        end
        GBIns:startBattle(
            GBIns.cur_team,
            StageId,
            function(data)
                -- body
                BattleData.pms = data
                SwitchToScene("BattleScene") --跳转到战斗场景
            end,
            function()
                -- body
            end,
            nil,
            nil,
            isClean
        )
    end
end

function BattleSetting:onEmojiSliderChange(val)
    self.txEmoji.text = "" .. Util.Int(val * 100)
end

function BattleSetting:onGuideToggleClick()
    local guideState = UnityEngine.PlayerPrefs.GetInt("AIGUIDENOTI", 1)
    guideState = (guideState + 1) % 2
    UnityEngine.PlayerPrefs.SetInt("AIGUIDENOTI", guideState)
    self.guideCheckGo:SetActive(guideState == 1)
end

function BattleSetting:Show(b)
    self.gameObject:SetActive(b)
    if self.onShow ~= nil then
        self.onShow(b, true)
    end
    if b then
        --返回键注册
        DD:AddBackBtn(
            function()
                self:OnCloseClick()
            end
        )

        EasyTouch.SetEnabled(false)

        self.voiceComponent:LoadSetting()

        self.condItems[1]:SetTitle(GetUITransTex(10389))
        self.condItems[2]:SetTitle(GetUITransTex(10390))
        self.condItems[3]:SetTitle(GetUITransTex(10391))

        if self.battleScene:getBattleType() == BattleType.PVP then
            local cond1 = StageCondConfig.instance():getCfgWithID(10001)
            self.condItems[1]:SetCond(false, cond1)
            self.condItems[2]:SetContent(GetUITransTex(10514))
            local lose_cond = StageCondConfig.instance():getCfgWithID(20001)
            self.condItems[3]:SetCond(false, lose_cond)
        else
            local battleLogic = self.battleScene.battleLogic
            local win_cond = self.battleScene.battleLogic.win_cond
            local cond = self.battleScene.battleLogic.cond
            local lose_cond = self.battleScene.battleLogic.lose_cond or 20001
            if win_cond ~= nil then
                local cond1 = StageCondConfig.instance():getCfgWithID(win_cond)
                self.condItems[1]:SetCond(false, cond1)
            end

            if cond ~= nil then
                local cond2 = StageCondConfig.instance():getCfgWithID(cond)
                self.condItems[2]:SetCond(battleLogic:checkWinCond(cond), cond2)
            end

            local loseCondCfg = StageCondConfig.instance():getCfgWithID(lose_cond)
            self.condItems[3]:SetCond(false, loseCondCfg)
        end

        --天气
        local wJo = self.battleScene.battleLogic.weather_cfg
        if wJo ~= nil then
            self.tx_weather.text = wJo.name .. "\n" .. wJo.desc
        end
        for i = 1, 4 do
            self.shilinums[i] = 0
        end

        local index = 1
        local cfgs = Relation2Config.instance():getConfigs()
        for k, v in pairs(cfgs) do
            local itemk = v.id
            local item = v

            if item.type == 1 then
                self.shilis[index].text = item.name
                local expNow = 0

                -- if LG.GB.JibanDic:ContainsKey(item.Id) then
                local p = GBIns:getShiliWithId(itemk)
                if p then
                    expNow = p.exp
                    for i = 1, #item.RelationItems do
                        if expNow >= item.RelationItems[i].relation_pt then
                            -- self.shilinums[2] =
                            -- local sid = item.RelationItems[i].rew_skill1
                            -- local sJo = SkillConfig.instance():getConfigWithId(sid)
                            -- local bJo = BuffConfig.instance():getConfigWithId(sJo.buff)
                            -- if bJo.type == 47 then
                            --     self.shilinums[2] = self.shilinums[2] + sJo.Val1
                            -- elseif bJo.Type == 48 then
                            --     self.shilinums[3] = self.shilinums[3] + sJo.Val1
                            -- elseif bJo.Type == 49 then
                            --     self.shilinums[4] = self.shilinums[4] + sJo.Val1
                            -- elseif bJo.Type == 18 then
                            --     self.shilinums[0] = self.shilinums[0] + sJo.Val1
                            -- end
                            for j = 1, 4 do
                                self.shilinums[j] = self.shilinums[j] + item.RelationItems[i]["addAttr" .. j]
                            end
                        else
                            break
                        end
                    end
                else
                    -- self.shilis[index].text = item.name .. GetUITransTex(10514)
                end
                index = index + 1
            end
        end
        --工会加成
        for i = 1, 4 do
            self.guildnums[i] = 0
        end

        local showGuildNode = not (self.battleScene.isPVP or self.battleScene.isAsynPVP)

        self.guildNode:SetActive(showGuildNode)
        self.guildNode:SetActive(false)
        if showGuildNode and GBIns:inGuild() then
            local guildLv = GBIns:getGuildLv()
            local cfg = GuildConfig.instance():getCfgByLv(guildLv)
            self.guildnums[1] = cfg.hp
            self.guildnums[2] = cfg.atk
            self.guildnums[3] = cfg.def1
            self.guildnums[4] = cfg.def2
        end

        local round = self.battleScene.battleLogic.round
        self.t_round.text = math.ceil(round / 2)
        self.t_roundMax.text = 15

        for i = 1, 4 do
            self.shilis[i].text = string.format(GetUITransTex(10394), GetUITransTex(10006 + i), self.shilinums[i])
        end
        for i = 1, 4 do
            self.guilds[i].text = string.format(GetUITransTex(10394), GetUITransTex(10006 + i), self.guildnums[i])
        end
    else
        --删除一个返回键
        DD:DelOneBackBtn()
    end
end

function BattleSetting:OnBackClick()
    --self:Show(false);
    --LG.GB.CancelBattleReq();
    --self.battleScene.ResultPve:Show(false);
    if GBIns:isRunningBattleTuto() then
        PopBox:ShowPopID(20177)
        return
    end
    self:Show(false)

    self.onSurrender()
end

function BattleSetting:OnCloseClick()
    self:saveSetting()
    local co =
        coroutine.start(
        function()
            coroutine.step(1)
            EasyTouch.SetEnabled(true)
            coroutine.stop(co)
        end,
        self.transform
    )
    self:Show(false)
end

function BattleSetting:OnCancelClick()
    self:saveSetting()
    local co =
        coroutine.start(
        function()
            coroutine.step(1)
            EasyTouch.SetEnabled(true)
            coroutine.stop(co)
        end,
        self.transform
    )
    self:Show(false)
end

function BattleSetting:saveSetting( )
    self.voiceComponent:SaveSetting()
    UnityEngine.PlayerPrefs.SetInt("PVP_EMOJI_ALPHA", tonumber(self.txEmoji.text))
    if self.afterSaveSetting ~= nil then
        self.afterSaveSetting()
    end
end

return BattleSetting
