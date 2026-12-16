local ShowResultPuppet = {}
ShowResultPuppet.__index = ShowResultPuppet
local UnitConfig = import("Config.UnitConfig")
local LuaResManager = require("Utils.LuaResManager")
local SoundUtil = import("Utils.SoundUtil")

function ShowResultPuppet:New(bs, go, onend)
    -- body
    local self = {}
    setmetatable(self, ShowResultPuppet)
    self.onend = onend
    self.gameObject = go
    self.transform = go.transform

    self.battleScene = bs

    copyBlackBorder(self.transform:Find("draw"))
    copyBlackBorder(self.transform:Find("Fail"))
    copyBlackBorder(self.transform:Find("SuccessNew"))

    self.an_success = self.transform:Find("SuccessNew"):GetComponent("Animation")
    self.an_fail = self.transform:Find("Fail"):GetComponent("Animation")

    local ld_success = self.transform:Find("SuccessNew"):GetComponent("LuaDelegateBehavior")
    local ld_fail = self.transform:Find("Fail"):GetComponent("LuaDelegateBehavior")

    ld_success:AddFrameEvent("AnimEnd", NOP)
    ld_fail:AddFrameEvent("AnimEnd", NOP)
    ld_success:AddFrameEvent("ShowBtn", NOP)
    ld_fail:AddFrameEvent("ShowBtn", NOP)

    copyBlackBorder(self.transform:Find("Fail"))

    self.an_draw = self.transform:Find("draw"):GetComponent("Animation")

    self.tex_next = self.an_fail.transform:Find("Next/n"):GetComponent("Text")
    self.tex_next2 = self.an_success.transform:Find("Next/n"):GetComponent("Text")

    self.btn_success = self.an_success.transform:Find("bg"):GetComponent("JButton")
    self.btn_success:SetOnClickLuaCallback(handler(self, self.ClickToMain))

    self.btn_fail = self.an_fail.transform:Find("bg"):GetComponent("JButton")
    self.btn_fail:SetOnClickLuaCallback(handler(self, self.ClickToMain))

    self.btn_draw = self.an_draw.transform:Find("bg"):GetComponent("JButton")
    self.btn_draw:SetOnClickLuaCallback(handler(self, self.ClickToMain))

    self.an_fail.clip.legacy = true
    self.an_success.clip.legacy = true
    self.an_draw.clip.legacy = true

    self.an_success.gameObject:SetActive(false)
    self.an_fail.gameObject:SetActive(false)
    self.an_draw.gameObject:SetActive(false)

    self.gameObject:SetActive(false)

    self.tw_next2 = nil
    self.tw_next = nil
    self.en_cheng = self.an_success.transform:Find("en_cheng")
    self.cheng = self.an_success.transform:Find("cheng")
    self.gong =  self.an_success.transform:Find("gong")
    self.go_fail_cheng = self.an_fail.transform:Find("cheng").gameObject
    self.go_fail_gong = self.an_fail.transform:Find("gong").gameObject
    self.go_fail_en_cheng = self.an_fail.transform:Find("en_chenggong").gameObject
    if isENChannel() then
        if getCurrentLan() == "English" or getCurrentLan() == "Thai" then
            self.en_cheng.gameObject:SetActive(true)
            self.cheng.gameObject:SetActive(false)
            self.gong.gameObject:SetActive(false)
            self.go_fail_cheng:SetActive(false)
            self.go_fail_gong:SetActive(false)
            self.go_fail_en_cheng:SetActive(true)
        else
            self.go_fail_cheng:SetActive(true)
            self.go_fail_gong:SetActive(true)
            self.go_fail_en_cheng:SetActive(false)
            self.en_cheng.gameObject:SetActive(false)
            self.cheng.gameObject:SetActive(true)
            self.gong.gameObject:SetActive(true)
        end
    else
        self.go_fail_cheng:SetActive(true)
        self.go_fail_gong:SetActive(true)
        self.go_fail_en_cheng:SetActive(false)
        self.en_cheng.gameObject:SetActive(false)
        self.cheng.gameObject:SetActive(true)
        self.gong.gameObject:SetActive(true)
    end
        

    return self
end

function ShowResultPuppet:destruct( )
    self.battleScene = nil
    
end

--加载角色立绘
function ShowResultPuppet:LoadHeroFg(HInfo)
    --切换立绘
    local tr_parent = self.transform:Find("SuccessNew/charPos")
    local hego = tr_parent:Find("heroSp")
    if hego ~= nil then
        destroy(hego.gameObject)
    end

    local skin = ""
    if HInfo.skinid > 0 then
        skin = "_" .. HInfo.skinid
    end
    local spID = HInfo.id .. skin

    resMgr:LoadFgHeroSelectAysn(
        spID,
        function(go)
            -- body
            local Spine = go
            Spine.name = "heroSp"
            Spine.transform:SetParent(tr_parent)
            Spine.transform.localPosition = Vector3.zero
            Spine.transform.localScale = Vector3(1, 1, 1)
            Spine:GetComponent("Image").raycastTarget = false
            go:SetActive(true)
        end
    )
end

function ShowResultPuppet:Show(isWin, isDraw, data)
    if self.gameObject.activeSelf then
        do
            return
        end
    end

    if isDraw then
        self.go_Rank = self.transform:Find("draw/Rank").gameObject
        self.go_tex = self.transform:Find("draw/Rank/t").gameObject
        self.tex_Rank = self.transform:Find("draw/Rank/num"):GetComponent("Text")
    else
        local ggc = import("Config/data/GameConfig")
        if not isWin then
            SoundUtil.instance():playBGM(ggc.lose_bgm)
            self.go_Rank = self.transform:Find("Fail/Rank").gameObject
            self.go_tex = self.transform:Find("Fail/Rank/t").gameObject
            self.tex_Rank = self.transform:Find("Fail/Rank/num"):GetComponent("Text")
        else
            SoundUtil.instance():playBGM(ggc.win_bgm)
            self.go_Rank = self.transform:Find("SuccessNew/Rank").gameObject
            self.go_tex = self.transform:Find("SuccessNew/Rank/t").gameObject
            self.tex_Rank = self.transform:Find("SuccessNew/Rank/num"):GetComponent("Text")
        end
    end

    self.go_Rank:SetActive(false)

    if data ~= nil then
        local gameData = data
        self.go_Rank:SetActive(true)
        self.tex_Rank.text = gameData.asyn_data.rank
    end

    self.btn_success.enabled = true

    self.gameObject:SetActive(true)
    self.an_success.gameObject:SetActive(false)
    self.an_fail.gameObject:SetActive(false)
    self.an_draw.gameObject:SetActive(false)

    --胜利语音
    local voice = {}
    local Heros = {}
    local my_team = self.battleScene.battleLogic.my_team
    for i = 1, #my_team do
        local teamH = my_team[i]
        if teamH.cfg_id < 20000 then
            table.insert(voice, teamH.cfg_id)
            table.insert(Heros, teamH)
        end
    end
    math.randomseed(os.time())
    if #voice > 0 then
        local index = math.random(#voice)
        if isWin then
            LuaResManager:PlayVoice(voice[index] .. "_win")
            --加载角色
            self:LoadHeroFg(Heros[index])
        else
            LuaResManager:PlayVoice(voice[index] .. "_fail")
        end
    end

    if isWin then
        self.an_success.gameObject:SetActive(true)

        if self.tw_next2 ~= nil then
            self.tw_next2:Kill()
        end
        self.tex_next2.color = Color(1, 1, 1, 1)
        self.tw_next2 = self.tex_next2:DOFade(0, 1):SetLoops(-1, DG.Tweening.LoopType.Yoyo)

        self.an_success:Play()
    else
        --平局
        if isDraw then
            self.an_draw.gameObject:SetActive(true)

            if self.tw_next ~= nil then
                self.tw_next:Kill()
            end
            self.tex_next.color = Color(1, 1, 1, 1)
            self.tw_next = self.tex_next:DOFade(0, 1):SetLoops(-1, DG.Tweening.LoopType.Yoyo)

            self.an_draw:Play()
        else
            self.an_fail.gameObject:SetActive(true)

            if self.tw_next ~= nil then
                self.tw_next:Kill()
            end
            self.tex_next.color = Color(1, 1, 1, 1)
            self.tw_next = self.tex_next:DOFade(0, 1):SetLoops(-1, DG.Tweening.LoopType.Yoyo)

            self.an_fail:Play()
        end
    end

    self.battleScene:DelWeather();
end

function ShowResultPuppet:ClickToMain()
    self:AfterClickToMain()
end

function ShowResultPuppet:AfterClickToMain()
    self.onend()
end

function ShowResultPuppet:Hide()
    self.gameObject:SetActive(false)
end

return ShowResultPuppet
