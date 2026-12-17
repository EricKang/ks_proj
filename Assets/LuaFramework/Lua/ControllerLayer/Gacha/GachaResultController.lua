local AsyncUI = require("Utils.AsyncUI")
local GachaResultController = {}

GachaResultController.__index = GachaResultController

local LuaResManager = require("Utils.LuaResManager")

local UnitJoConfig = require "Config.UnitConfig"
local DressJoConfig = require "Config.DressConfig"
local ItemDic = require "Config.ItemDic"
local RoleCvJoDic = require "Config.RoleCvConfig"
local ShareBoxLayer = import("..TwoStageBox.ShareBoxLayer")

function GachaResultController:New(parentTransform, onfinished, onSkipClick, onloadcomplete)
    local self = {}
    setmetatable(self, GachaResultController)
    self.parentTransform = parentTransform
    self.onfinished = onfinished
    self.onSkipClick = onSkipClick
    self._uiClass = GachaResultController
    return AsyncUI.begin(self, "ControllerLayer.Gacha.GachaResultController", AsyncUI.pack(parentTransform, onfinished, onSkipClick), onloadcomplete)
end

function GachaResultController:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Cover/blankborder",
        "UI/Gacha/GachaResultController"
    }, oncomplete)
end

function GachaResultController:afterpreload(parentTransform, onfinished, onSkipClick)


    self.onfinished = onfinished
    self.onSkipClick = onSkipClick

    LuaResManager:loadRes(
        "Gacha",
        "GachaResultController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            --copyBlackBorder(self.transform);
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one

            local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
            ld:SetOnDestroyDelegate(handler(self, self.onDestroy))
        end, true, false)
    )

    self.anim = self.transform:GetComponent("Animator")

    self.nextBtn = self.transform:Find("bg")
    self.nextBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            --self:OnClose()
            self:GoToEnd()
        end, true, false)
    )

    self.skipBtn = self.transform:Find("skipBtn")
    self.skipBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            self:OnSkipClick()
        end, true, false)
    )

    self.go_bg1 = self.transform:Find("bg1").gameObject
    self.go_bg1:SetActive(false)
    self.go_bg2 = self.transform:Find("bg2").gameObject
    self.go_bg2:SetActive(false)

    self.go_before0 = self.transform:Find("chouka_renwu_qianzhi/lizi_bai").gameObject
    self.go_before0:SetActive(false)
    self.go_before1 = self.transform:Find("chouka_renwu_qianzhi/lizi_lan").gameObject
    self.go_before1:SetActive(false)
    self.go_before2 = self.transform:Find("chouka_renwu_qianzhi/lizi_zi").gameObject
    self.go_before2:SetActive(false)
    self.go_before3 = self.transform:Find("chouka_renwu_qianzhi/lizi_jin").gameObject
    self.go_before3:SetActive(false)
    self.go_before4 = self.transform:Find("chouka_renwu_qianzhi/lizi_zi_jin").gameObject
    self.go_before4:SetActive(false)

    self.go_niudan0_char = self.transform:Find("cniudan_1").gameObject
    self.go_niudan0_char:SetActive(false)
    self.go_niudan1_char = self.transform:Find("cniudan_2").gameObject
    self.go_niudan1_char:SetActive(false)
    self.go_niudan2_char = self.transform:Find("cniudan_3").gameObject
    self.go_niudan2_char:SetActive(false)
    self.go_niudan3_char = self.transform:Find("cniudan_4").gameObject
    self.go_niudan3_char:SetActive(false)

    self.go_niudan0_dress = self.transform:Find("niudan_1").gameObject
    self.go_niudan0_dress:SetActive(false)
    self.go_niudan1_dress = self.transform:Find("niudan_2").gameObject
    self.go_niudan1_dress:SetActive(false)
    self.go_niudan2_dress = self.transform:Find("niudan_3").gameObject
    self.go_niudan2_dress:SetActive(false)
    self.go_niudan3_dress = self.transform:Find("niudan_4").gameObject
    self.go_niudan3_dress:SetActive(false)

    self.go_hero = self.transform:Find("HeroBase").gameObject
    self.go_hero:SetActive(false)
    self.go_dress = self.transform:Find("DressBase").gameObject
    self.go_dress:SetActive(false)
    self.go_frag = self.transform:Find("FragBase").gameObject
    self.go_frag:SetActive(false)

    self.go_new = self.transform:Find("HeroBase/bluebg/new").gameObject
    self.go_suipian = self.transform:Find("HeroBase/suipian").gameObject
    self.img_suipian = self.transform:Find("HeroBase/suipian/content/img"):GetComponent("Image")
    self.tex_suipian_name = self.transform:Find("HeroBase/suipian/content/namebg/name"):GetComponent("Text")
    self.tex_suipian_num = self.transform:Find("HeroBase/suipian/content/nus/num"):GetComponent("Text")

    self.getBtn = self.transform:Find("HeroBase/suipian/out/btn"):GetComponent("JButton")
    self.getBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            -- self:OnGetClick()
        end, true, false)
    )
    self.tex_get_num = self.transform:Find("HeroBase/suipian/out/num"):GetComponent("Text")

    self.tx_h_name = self.transform:Find("HeroBase/name"):GetComponent("Text")
    self.tx_h_talk_name = self.transform:Find("HeroBase/talkBox/name"):GetComponent("Text")
    self.tx_h_talk = self.transform:Find("HeroBase/talkBox/text"):GetComponent("Text")
    self.tx_h_job = self.transform:Find("HeroBase/job"):GetComponent("Text")
    self.img_h_job = self.transform:Find("HeroBase/jobIcon/jobIcon"):GetComponent("Image")

    self.img_rarity = self.transform:Find("HeroBase/rare"):GetComponent("Image")
    self.img_rarity2 = self.transform:Find("DressBase/rare"):GetComponent("Image")

    self.img_element = self.transform:Find("HeroBase/element"):GetComponent("Image")

    self.tx_d_name = self.transform:Find("DressBase/name"):GetComponent("Text")
    self.img_d_img = self.transform:Find("DressBase/lizhuang"):GetComponent("Image")

    self.img_frag = self.transform:Find("FragBase/lizhuang"):GetComponent("Image")
    self.fragName2 = self.transform:Find("FragBase/name2"):GetComponent("Text")
    self.fragName = self.transform:Find("FragBase/name"):GetComponent("Text")
    self.fragRarity = self.transform:Find("FragBase/rare"):GetComponent("Image")

    self.go_stars = {}
    for i = 1, 6 do
        local go = self.transform:Find("rate/star (" .. i .. ")").gameObject
        go:SetActive(false)
        table.insert(self.go_stars, go)
    end

    self.UnitJoDic = UnitJoConfig.instance()
    self.DressJoDic = DressJoConfig.instance()
    self.ItemJoDic = ItemDic.instance()
    self.RoleCvJoDic = RoleCvJoDic.instance()

    self.tw_danim = nil

    local shareBtn = self.transform:Find("shareBtn")
    shareBtn:GetComponent("JButton"):SetOnClickLuaCallback(
        AsyncUI.action(function()
            AsyncUI.new(ShareBoxLayer, getRootPos())
        end, true, false)
    )
    shareBtn.gameObject:SetActive(isBiliBiliChannel())
    shareBtn.gameObject:SetActive(false)
    local _platform = Util.GetRunningPlatform()
    if _platform == "Android" then
    --shareBtn.gameObject:SetActive(true)
    end

    self.gameObject:SetActive(false)

    --返回键注册
    DD:AddBackBtn(
        AsyncUI.action(function()
            self:OnClose()
        end, true, false)
    )

    return self

end

--强制结束
function GachaResultController:GoToEnd()
    if self.isend then
        self:OnClose()
    else
        self:onDestroy()
        --停止所有dotween
        self.isend = true
        if self.psNow then
            self.psNow.transform:Find("once").gameObject:SetActive(false)
        end
        if self.isendType == 1 then
            --纪年
            self.anim:SetInteger("state", 4)
        elseif self.isendType == 2 then
            --角色
            self:ShakeCamera(0, 0, 0)
            self:ShowHero()
            self.anim:SetInteger("state", 3)
            self.go_before0:SetActive(false)
            self.go_before1:SetActive(false)
            self.go_before2:SetActive(false)
            self.go_before3:SetActive(false)
            self.go_before4:SetActive(false)
        elseif self.isendType == 3 then
        end
    end
end

function GachaResultController:ForceToEnd(time)
    if self.tw_end ~= nil then
        self.tw_end:Kill()
    end
    self.tw_end =
        self.transform:DOScaleZ(1, time):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.isend = true
            end, true, false)
        )
    )
end

function GachaResultController:ShakeCamera(dir, shakeNum, time)
    -- if (GB.Instance.LockShakeAndFps)
    -- {
    --     return;
    -- }
    ShakeManager.ShakeObj(self.gameObject, time, dir, shakeNum)
end

function GachaResultController:ShowHero()
    local hJo = nil
    if self.Gr > 10000 and self.Gr < 20000 then
        hJo = self.UnitJoDic:getCfgWithId(self.Gr)
    else
        local itJo = self.ItemJoDic:getItemCfgWithId(self.Gr)
        hJo = self.UnitJoDic:getCfgWithId(itJo.value)
    end

    if self.Gr > 10000 and self.Gr < 20000 then
        self:LoadHeroFg(self.Gr)

        self.go_new:SetActive(true)
        self.go_suipian:SetActive(false)
    else
        local itJo = self.ItemJoDic:getItemCfgWithId(self.Gr)

        self:LoadHeroFg(hJo.id)

        self.go_new:SetActive(false)
        self.go_suipian:SetActive(true)
        self.tex_suipian_num.text = "x" .. hJo.Resolve[1].count

        if DD.SkillAtlas[itJo.icon] then
            self.tex_suipian_name.text = itJo.name
            self.img_suipian.sprite = DD.SkillAtlas[itJo.icon]

            local its = itJo.Sale[1]
            local itName = self.ItemJoDic:getItemCfgWithId(its.id).name
            local itNum = its.count * hJo.Resolve[1].count
            self.tex_get_num.text = GetUITransTex(10056) .. " " .. itName .. "<color=#FFFF00FF>x" .. itNum .. "</color>"
        end
    end

    self.starNum = hJo.rarity
    self.tx_h_job.text = hJo.job_name
    self.img_h_job.sprite = DD.Atlas["b" .. hJo.job]
    self.tx_h_name.text = hJo.name
    self.tx_h_talk_name.text = hJo.name

    if hJo.rarity == 3 then
        self.img_rarity.sprite = DD.Atlas["rare1"]
        self.go_niudan0_char:SetActive(true)
    elseif hJo.rarity == 4 then
        self.img_rarity.sprite = DD.Atlas["rare2"]
        self.go_niudan1_char:SetActive(true)
    elseif hJo.rarity == 5 then
        self.img_rarity.sprite = DD.Atlas["rare3"]
        self.go_niudan2_char:SetActive(true)
    elseif hJo.rarity == 6 then
        self.img_rarity.sprite = DD.Atlas["rare4"]
        self.go_niudan3_char:SetActive(true)
    end

    self.img_element.sprite = DD.SkillAtlas["attr_" .. hJo.element]

    if hJo.rarity == 3 then
        -- SeManager.Instance:PlaySe("gacha_find_r");
        SeManager.Instance:PlaySe("ui_gacha_hero_r")
    elseif hJo.rarity == 4 then
        -- SeManager.Instance:PlaySe("gacha_find_r");
        SeManager.Instance:PlaySe("ui_gacha_hero_r")
    elseif hJo.rarity == 5 then
        -- SeManager.Instance:PlaySe("gacha_find_ur");
        SeManager.Instance:PlaySe("ui_gacha_hero_ur")
    elseif hJo.rarity == 6 then
        -- SeManager.Instance:PlaySe("gacha_find_mr");
        SeManager.Instance:PlaySe("ui_gacha_hero_ur")
    end

    if hJo.rarity < 5 then
        self.go_hero:SetActive(true)
        self.Spine.gameObject:SetActive(true)
        local cvStr = hJo.id .. "_get"
        local cvGetCfg = self.RoleCvJoDic:getCfgWithId(cvStr)
        if cvGetCfg then
            self.close_time = 0
            LuaResManager:PlayVoice(cvStr, AsyncUI.action(function(duration)
                self.close_time = (duration or 0) + 1.0
            end, true, false))
            self.tx_h_talk.text = cvGetCfg.desc
        else
            self.tx_h_talk.text = hJo.role_lines
        end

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
    else
        self.go_hero:SetActive(true)
        self.Spine.gameObject:SetActive(false)
        self.tw_danim =
            self.transform:DOScaleZ(1, 0.2):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.Spine.gameObject:SetActive(true)
                    local cvStr = hJo.id .. "_get"
                    local cvGetCfg = self.RoleCvJoDic:getCfgWithId(cvStr)
                    if cvGetCfg then
                        self.close_time = 0
            LuaResManager:PlayVoice(cvStr, AsyncUI.action(function(duration)
                self.close_time = (duration or 0) + 1.0
            end, true, false))
                        self.tx_h_talk.text = cvGetCfg.desc
                    else
                        self.tx_h_talk.text = hJo.role_lines
                    end
                    self.anim:SetInteger("state", 2)
                    self.anim.enabled = false
                    self.anim:Update(0)
                    DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                        funcToTweenAction(
                            AsyncUI.action(function()
                                self.anim.enabled = true
                            end, true, false)
                        )
                    ):Play()
                end, true, false)
            )
        )
    end
end

function GachaResultController:PlayPs(Gr)
    local close_time = 4.0

    if self.tw_danim ~= nil then
        self.tw_danim:Kill()
    end
    self.tw_danim = nil

    self.go_bg1:SetActive(false)
    self.go_bg2:SetActive(false)
    local starNum = 0
    if self.Gr > 20000 then
        self.isendType = 1

        close_time = 3.0
        self.go_bg2:SetActive(true)
        local dress = GBIns:getDressById(self.Gr)
        local dJo = self.DressJoDic:getDressById(dress.did)
        starNum = dJo.star
        self.tx_d_name.text = dJo.name

        loadSprite(self.img_d_img, "dress_" .. dress.did, dress.did, "Dress")

        if dJo.rarity == 3 then
            self.img_rarity2.sprite = DD.Atlas["rare1"]
            self.go_niudan0_dress:SetActive(true)
            self.psNow = self.go_niudan0_dress
        elseif dJo.rarity == 4 then
            self.img_rarity2.sprite = DD.Atlas["rare2"]
            self.go_niudan1_dress:SetActive(true)
            self.psNow = self.go_niudan1_dress
        elseif dJo.rarity == 5 then
            self.img_rarity2.sprite = DD.Atlas["rare3"]
            self.go_niudan2_dress:SetActive(true)
            self.psNow = self.go_niudan2_dress
        elseif dJo.rarity == 6 then
            self.img_rarity2.sprite = DD.Atlas["rare4"]
            self.go_niudan3_dress:SetActive(true)
            self.psNow = self.go_niudan3_dress
        end

        if dJo.rarity == 3 then
            -- SeManager.Instance:PlaySe("gacha_find_r")
            SeManager.Instance:PlaySe("ui_gacha_dress_r")
        elseif dJo.rarity == 4 then
            -- SeManager.Instance:PlaySe("gacha_find_r")
            SeManager.Instance:PlaySe("ui_gacha_dress_sr")
        elseif dJo.rarity == 5 then
            -- SeManager.Instance:PlaySe("gacha_find_ur")
            SeManager.Instance:PlaySe("ui_gacha_dress_ur")
        elseif dJo.rarity == 6 then
            -- SeManager.Instance:PlaySe("gacha_find_mr")
            SeManager.Instance:PlaySe("ui_gacha_dress_mr")
        end

        if dJo.rarity < 5 then
            self.go_dress:SetActive(true)
            self.anim:SetInteger("state", 2)
            self.anim.enabled = false
            self.anim:Update(0)
            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.anim.enabled = true
                    end, true, false)
                )
            ):Play()

            --强行停止
            self:ForceToEnd(2)
        else
            self.go_dress:SetActive(false)
            if self.tw ~= nil then
                self.tw:Kill()
            end
            self.tw =
                self.transform:DOScaleZ(1, 0):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.go_dress:SetActive(true)
                        self.anim:SetInteger("state", 2)
                        self.anim.enabled = false
                        self.anim:Update(0)
                        DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                            funcToTweenAction(
                                AsyncUI.action(function()
                                    self.anim.enabled = true
                                end, true, false)
                            )
                        ):Play()

                        --强行停止
                        self:ForceToEnd(2)
                    end, true, false)
                )
            )
        end
    else
        local showHero = false
        local hJo = nil
        if self.Gr > 10000 and self.Gr < 20000 then
            hJo = self.UnitJoDic:getCfgWithId(self.Gr)
            showHero = true
            self.isendType = 2
        else
            local itJo = self.ItemJoDic:getItemCfgWithId(self.Gr)
            if itJo.type == 5 then
                local fragId = itJo.Inners[1].id
                local fragNum = itJo.Inners[1].count
                itJo = self.ItemJoDic:getItemCfgWithId(fragId)
                hJo = self.UnitJoDic:getCfgWithId(itJo.value)
                self.isendType = 3 

                self.img_frag.sprite = DD.SkillAtlas[itJo.icon]
                self.fragName2.text = itJo.name .. " X" .. fragNum
                self.fragName.text = itJo.name
                self.fragRarity.sprite = DD.Atlas["rare" .. hJo.rarity - 2]
            else
                showHero = true
                self.isendType = 2
            end
            hJo = self.UnitJoDic:getCfgWithId(itJo.value)
        end

        if showHero then
            self.go_bg1:SetActive(true)
            self:ShakeCamera(0, 0.15, 2)

            if self.tw_danim2 ~= nil then
                self.tw_danim2:Kill()
            end

            if hJo.rarity == 3 then
                self.go_before0:SetActive(true)
                SeManager.Instance:PlaySe("ui_gacha_crystal_blue")
                self.psNow = self.go_niudan0_char
            elseif hJo.rarity == 4 then
                self.psNow = self.go_niudan1_char
                self.go_before1:SetActive(true)
                SeManager.Instance:PlaySe("ui_gacha_crystal_SR")
            elseif hJo.rarity == 5 then
                self.psNow = self.go_niudan2_char
                self.go_before2:SetActive(true)
                SeManager.Instance:PlaySe("ui_gacha_crystal_purple")
            elseif hJo.rarity == 6 then
                self.psNow = self.go_niudan3_char
                SeManager.Instance:PlaySe("ui_gacha_crystal_MR")
                math.randomseed(os.time())
                local tt = math.random(1, 4)
                if tt == 1 then
                    self.go_before3:SetActive(true)
                else
                    self.go_before4:SetActive(true)
                end
            end

            self.tw_danim2 =
                self.transform:DOScaleZ(1, 2):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        --self.go_before:SetActive(false);

                        --强行停止
                        self:ForceToEnd(2)

                        self:ShowHero()
                    end, true, false)
                )
            )
        else
            self.go_bg2:SetActive(true)
            self.go_frag:SetActive(true)
            self.anim:SetInteger("state", 5)
            self.anim.enabled = false
            self.anim:Update(0)
            DG.Tweening.DOTween.Sequence():AppendInterval(0):AppendCallback(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.anim.enabled = true
                    end, true, false)
                )
            ):Play()

            --强行停止
            self:ForceToEnd(2)
        end
    end
end

function GachaResultController:Show(bool, Gr)
    self.Gr = Gr

    self.gameObject:SetActive(bool)
    if bool then
        self.isend = false
        self.canClose = false

        self.go_hero:SetActive(false)
        self.go_dress:SetActive(false)
        if self.Spine ~= nil then
            self.Spine.gameObject:SetActive(false)
        end

        self.go_niudan0_char:SetActive(false)
        self.go_niudan1_char:SetActive(false)
        self.go_niudan2_char:SetActive(false)
        self.go_niudan3_char:SetActive(false)

        self.go_niudan0_dress:SetActive(false)
        self.go_niudan1_dress:SetActive(false)
        self.go_niudan2_dress:SetActive(false)
        self.go_niudan3_dress:SetActive(false)

        self:PlayPs(Gr)
    elseif not (bool) then
    end
end

function GachaResultController:LoadHeroFg(sid)
    if self.NowFg == sid then
        return
    end

    --卸载spine
    self:UnLoadHeroFg()
    self.NowFg = sid

    local fgName = "" .. self.NowFg
    local go = newSpine("home", fgName)
    self.Spine = go
    self.Spine:SetActive(true)
    self.Spine.transform:SetParent(self.transform)
    self.Spine.transform.localPosition = Vector3(322, 0, 0)
    self.Spine.transform.localScale = Vector3(0.85, 0.85, 1)

    self.Spine.gameObject:SetActive(false)
end

--卸载spine
function GachaResultController:UnLoadHeroFg(sid)
    self.NowFg = 0

    if self.Spine ~= nil then
        destroy(self.Spine.gameObject)
    end

    self.Spine = nil
    --Resources.UnloadUnusedAssets();
end

function GachaResultController:SetInfo(_ID)
    self:Show(true, _ID)
end

function GachaResultController:OnClose()
    --删除一个返回键
    DD:DelOneBackBtn()
    destroy(self.gameObject)
    self.onfinished(0)
end

function GachaResultController:OnSkipClick()
    --删除一个返回键
    DD:DelOneBackBtn()
    --self.gameObject:SetActive(false)
    destroy(self.gameObject)
    self.onSkipClick(self)
end

function GachaResultController:Destory()
    destroy(self.gameObject)
end

function GachaResultController:onDestroy()
    if self.tw ~= nil then
        self.tw:Kill()
    end

    if self.tw_danim ~= nil then
        self.tw_danim:Kill()
    end

    if self.tw_danim2 ~= nil then
        self.tw_danim2:Kill()
    end

    if self.tw_end ~= nil then
        self.tw_end:Kill()
    end
end


AsyncUI.install(GachaResultController, "ControllerLayer.Gacha.GachaResultController", 4, true)
return GachaResultController
