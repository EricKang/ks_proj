local AsyncUI = require("Utils.AsyncUI")
local LuaResManager = require("Utils.LuaResManager")
local List = require("Utils.List")
local TalkItem = import(".Story.TalkItem")
local StoryConfig = import("Config.StoryConfig")
local GBLua = import("Entity.GBLua")
local SoundUtil = import("Utils.SoundUtil")
local SDKManager = require("Utils.SDKManager")
local NicknameBox  = import(".TwoStageBox.NicknameBox")

local StoryControllerLayer = {
    isAutoNow = false,
    isFinishStory = false,
    str2 = {},
    story_event_played_id = 0,
    story_now = nil,
    WallPaper = "",
    Role_now = "",
    Role_name = "",
    Role_id1 = "",
    Role_id2 = "",
    Dialog = "",
    tw_cover = nil,
    index = 0,
    Timer = 0,
    char1_tws = {},
    char2_tws = {}
}

StoryControllerLayer.__index = StoryControllerLayer

function StoryControllerLayer:New(parentTransform, finFunc, onAllfinish, onloadcomplete)
    local self = {}
    setmetatable(self, StoryControllerLayer)
    self.parentTransform = parentTransform
    self.finFunc = finFunc
    self.onAllfinish = onAllfinish
    self._uiClass = StoryControllerLayer
    return AsyncUI.begin(self, "ControllerLayer.StoryControllerLayer", AsyncUI.pack(parentTransform, finFunc, onAllfinish), onloadcomplete)
end

function StoryControllerLayer:preload(oncomplete)
    AsyncUI.preload(self, {
        "UI/Story/StoryController"
    }, oncomplete)
end

function StoryControllerLayer:afterpreload(parentTransform, finFunc, onAllfinish)



    DD.CanClickBackBtn=false;

    self.finFunc = finFunc
    self.onAllfinish = onAllfinish

    LuaResManager:loadRes(
        "Story",
        "StoryController",
        AsyncUI.action(function(_prefab)
            local _go = newObject(_prefab)
            self.gameObject = _go
            self.transform = _go.transform
            _go.transform:SetParent(parentTransform)
            _go.transform.localPosition = Vector3.zero
            _go.transform.localScale = Vector3.one
            _go.transform.localPosition = Vector3.one
        end, true, false)
    )

    self.cvs = self.transform:GetComponent("CanvasGroup")

    self.LogBtn = self.transform:Find("LogBtn"):GetComponent("JButton")
    self.LogBtn:SetOnClickLuaCallback(handler(self, self.ShowLog))
    self.AutoBtn = self.transform:Find("AutoBtn"):GetComponent("JButton")
    self.AutoBtn:SetOnClickLuaCallback(handler(self, self.AutoStory))
    self.CancelBtn = self.transform:Find("Log/cancelBtn"):GetComponent("JButton")
    self.CancelBtn:SetOnClickLuaCallback(handler(self, self.CloseLog))
    self.AutoBtnImg = self.transform:Find("AutoBtn/img2").gameObject
    self.tr_Log = self.transform:Find("Log").gameObject
    self.logScroll = self.tr_Log:GetComponent("ScrollRect")
    self.trLogContent = self.transform:Find("Log/Mask/List")
    self.go_talkItem = self.transform:Find("Log/Mask/List/talkitem").gameObject
    self.go_talkItem:SetActive(false)

    self.talkItems = List:New("TalkItem")
    local go = nil
    for i = 1, 5 do
        go = newObject(self.go_talkItem)
        go.transform:SetParent(self.go_talkItem.transform.parent, false)
        go:SetActive(false)
        local tb = TalkItem:New(go)
        self.talkItems:Add(tb)
    end

    self.go_next = self.transform:Find("next").gameObject
    self.go_next:SetActive(false)

    self.go_talkBox = self.transform:Find("talkBox").gameObject
    self.go_talkBox:SetActive(false)

    self.transform:Find("Select/grid/SelectItem0"):GetComponent("JButton"):SetOnClickLuaCallback(
        handler(self, self.OnSelect1Click)
    )
    self.transform:Find("Select/grid/SelectItem1"):GetComponent("JButton"):SetOnClickLuaCallback(
        handler(self, self.OnSelect2Click)
    )
    self.transform:Find("Select/grid/SelectItem2"):GetComponent("JButton"):SetOnClickLuaCallback(
        handler(self, self.OnSelect3Click)
    )

    self.str_select = List:New("int")
    self.go_select = self.transform:Find("Select").gameObject
    self.tex_select = List:New("Text")
    for i = 0, 2 do
        local tex_se = self.transform:Find("Select/grid/SelectItem" .. i .. "/t"):GetComponent("Text")
        self.tex_select:Add(tex_se)
        self.str_select:Add(0)
    end
    self.go_select:SetActive(false)

    self.go_nameBg = self.transform:Find("talkBox/nameBg").gameObject
    self.tex_name = self.transform:Find("talkBox/name"):GetComponent("Text")
    self.tex_content = self.transform:Find("talkBox/text"):GetComponent("Text")

    self.fg1 = self.transform:Find("fg1")
    self.fg2 = self.transform:Find("fg2")
    self.sibling1 = self.fg1:GetSiblingIndex()
    self.sibling2 = self.fg2:GetSiblingIndex()

    self.img_char1 = self.transform:Find("fg1/img"):GetComponent("Image")
    self.img_char2 = self.transform:Find("fg2/img"):GetComponent("Image")

    self.img_char1_holo = self.transform:Find("fg1/img/holo"):GetComponent("Image")
    self.img_char2_holo = self.transform:Find("fg2/img/holo"):GetComponent("Image")

    self.img_face1 = self.transform:Find("fg1/img/face"):GetComponent("Image")
    self.img_face2 = self.transform:Find("fg2/img/face"):GetComponent("Image")

    self.rect_char1 = self.transform:Find("fg1"):GetComponent("RectTransform")
    self.rect_char2 = self.transform:Find("fg2"):GetComponent("RectTransform")

    self.img_bg = self.transform:Find("bg"):GetComponent("Image")

    local w = UnityEngine.Screen.width;
    local h = UnityEngine.Screen.height;
    local oldPer = 16.0 / 9.0;
    if w/h > oldPer then
        local bg_tr = self.transform:Find("bg");
        bg_tr.localScale = Vector3((w/h)/oldPer,(w/h)/oldPer,1);
    end

    self.nextBtn = self.transform:Find("black"):GetComponent("JButton")
    self.nextBtn:SetOnClickLuaCallback(handler(self, self.OnNextClickDown))
    self.nextBtnColor = self.nextBtn:GetComponent("Image")

    self.skipBtn = self.transform:Find("skipBtn"):GetComponent("JButton")
    self.skipBtn:SetOnClickLuaCallback(handler(self, self.OnSkipClick))

    self.img_cover = self.transform:Find("cover"):GetComponent("Image")
    self.img_cover.color = Color(0, 0, 0, 0)
    self.img_cover.gameObject:SetActive(false) 

    self.storylist = List:New("string")

    local ld = self.gameObject:AddComponent(typeof(LuaFramework.LuaDelegateBehavior))
    ld:SetOnUpdateDelegate(handler(self, self.onUpdate))

    self.forceBalckGo = self.transform:Find("bgblack").gameObject
    self.forceBalckGo:SetActive(false)

    self:Show(false)

    return self

end

function StoryControllerLayer:Show(bool)
    self.gameObject:SetActive(bool)
    if bool then
        self.lastBGM = SoundUtil.instance().curMusicName
        SoundUtil.instance():stopBGM(0)

        self.storylist:Clear()
        self.isAutoNow = false
        self.AutoBtnImg:SetActive(false)
        self.transform.localPosition = Vector3(0, 0, 0)
        self.isFinishStory = false
        self.tr_Log.gameObject:SetActive(false)

        --根据教程状态设置按钮状态
        local bool = self:getTutoState()
        self.skipBtn.gameObject:SetActive(bool)
        self.AutoBtn.gameObject:SetActive(bool)
        self.LogBtn.gameObject:SetActive(bool)
    else
        
    end
end

function StoryControllerLayer:ResetStory()
    self.img_char1.gameObject:SetActive(false)
    self.img_char2.gameObject:SetActive(false)

    self.img_char1_holo.gameObject:SetActive(false)
    self.img_char2_holo.gameObject:SetActive(false)

    self.go_select:SetActive(false)

    self.WallPaper = ""
    self.Role_now = ""
    self.Role_id1 = ""
    self.Role_id2 = ""
    self.story_now = nil
    self.Role_name = ""
end

function StoryControllerLayer:ShowSelect(sel)
    local username = GBLua.Instance():getUserName()
    self.go_select:SetActive(true)
    for i = 1, self.tex_select:Count() do
        self.tex_select[i].transform.parent.gameObject:SetActive(false)
    end

    self.str_select:Clear()
    local str1 = string.split(sel, "|")

    for i = 1, #str1 do
        self.tex_select[i].transform.parent.gameObject:SetActive(true)
        self.str2 = string.split(str1[i], ";")

        self.str2[1] = string.gsub(self.str2[1], "{player}", username)
        self.str2[2] = string.gsub(self.str2[2], "{player}", username)
        self.tex_select[i].text = self.str2[1]
        self.str_select:Add(tonumber(self.str2[2]))
    end
end

function StoryControllerLayer:OnSelect1Click(go)
    self.go_select:SetActive(false)

    self.storylist:Add("" .. "|" .. self.tex_select[1].text)
    self.story_event_played_id = self.str_select[1]
    self.story_event_played_id = self.story_event_played_id - 1
    self:RefeshScene()
end

function StoryControllerLayer:OnSelect2Click(go)
    self.go_select:SetActive(false)

    self.storylist:Add("" .. "|" .. self.tex_select[2].text)
    self.story_event_played_id = self.str_select[2]
    self.story_event_played_id = self.story_event_played_id - 1
    self:RefeshScene()
end

function StoryControllerLayer:OnSelect3Click(go)
    self.go_select:SetActive(false)

    self.storylist:Add("" .. "|" .. self.tex_select[3].text)
    self.story_event_played_id = self.str_select[3]
    self.story_event_played_id = self.story_event_played_id - 1
    self:RefeshScene()
end

function StoryControllerLayer:ShakeImg(isLeft)
    if isLeft then
        ShakeManager.ShakeObj(self.img_char1.gameObject, 0.3, 0, 0.2)
    else
        ShakeManager.ShakeObj(self.img_char2.gameObject, 0.3, 0, 0.2)
    end
end


function StoryControllerLayer:ShowLog(go)
    self.tr_Log.gameObject:SetActive(true)
    self:ShowAllLog()

    coroutine.start(AsyncUI.action(function()
        if not AsyncUI.step(1) then return end
        self.logScroll.verticalScrollbar.value = 0
    end, true, false), self.transform)

end

function StoryControllerLayer:CloseLog(go)
    self.tr_Log.gameObject:SetActive(false)
    -- if self.co_talkItemAsyn then
    --     coroutine.stop(self.co_talkItemAsyn)
    --     self.co_talkItemAsyn=nil;
    -- end
end

function StoryControllerLayer:AutoStory(go)
    if self.isAutoNow then
        self.isAutoNow = false
        self.AutoBtnImg:SetActive(false)

        self.LogBtn.gameObject:SetActive(true)
        self.skipBtn.gameObject:SetActive(true)
    else
        self.isAutoNow = true
        self.AutoBtnImg:SetActive(true)

        self.LogBtn.gameObject:SetActive(false)
        self.skipBtn.gameObject:SetActive(false)
    end
end

function StoryControllerLayer:ShowNickNameBoard()
    return AsyncUI.run(function()
    --if LG.GB.Str.Name == "" then
    local uname = GBIns:getUserName();
    if string.IsNullOrEmpty(uname) and GBIns:getLv() == 1 then
    --if false then
        -- CHECK POINT 72
        SDKManager.instance():TrackEvent({event = "gameevent_72"})
        
        
        AsyncUI.new(NicknameBox, getRootPos(), AsyncUI.action(function (name)
            self:AfterChangeNickName()
        end, true, false), 1)


    else
        self:AfterChangeNickName()
    end

    end)
end

function StoryControllerLayer:AfterChangeNickName()
    self:ChangeDialog()
end

function StoryControllerLayer:PlayStageStory(tp, stage, finishFunc)
    self:CloseAllStorylist()
    self.storylist:Clear()
    self:ResetStory()
    self.cvs.alpha = 1

    self.finFunc = finishFunc

    local t_info = string.format("%s_%s", tp, stage)

    self.story_now = nil
    self.story_now = StoryConfig.instance():getCfgWithTrigger(t_info)

    self.story_event_played_id = 0

    if self.story_now == nil then
        if self.finFunc ~= nil then
            self.finFunc()
            self.finFunc = nil
        end
        return
    end

    self:Show(true)
    self:RefeshScene()

    self.img_cover.gameObject:SetActive(true)
    self.img_cover.color = Color(0, 0, 0, 1)
    if self.tw_cover2 ~= nil then
        self.tw_cover2:Kill()
    end

    self.tw_cover2 =
        self.img_cover:DOFade(0, 0.8):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.img_cover.gameObject:SetActive(false)
            end, true, false)
        )
    )
end

function StoryControllerLayer:PlayStory(id, finishFunc)
    self:CloseAllStorylist()
    self.storylist:Clear()
    self:ResetStory()

    self.finFunc = finishFunc

    local scfg = StoryConfig.instance():getCfgWithId(id)

    if scfg == nil then
        if self.finFunc ~= nil then
            self.finFunc()
            self.finFunc = nil
        end
        DD.CanClickBackBtn=true;
        destroy(self.gameObject)
        return
    end

    self.story_now = scfg
    self.story_event_played_id = 0

    self:Show(true)
    self:RefeshScene()

    -- if (BattleScene.CurBattle == nil) then
    if true then
        self.cvs.alpha = 1

        self.img_cover.gameObject:SetActive(true)
        self.img_cover.color = Color(0, 0, 0, 1)
        if self.tw_cover2 ~= nil then
            self.tw_cover2:Kill()
        end
        self.tw_cover2 =
            self.img_cover:DOFade(0, 0.8):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.img_cover.gameObject:SetActive(false)
                end, true, false)
            )
        )
    else
        self.cvs.alpha = 0
        self.img_cover.gameObject:SetActive(false)
        if self.tw_cover2 ~= nil then
            self.tw_cover2:Kill()
        end
        self.tw_cover2 = self.cvs:DOFade(1, 0.3)
    end
end

function StoryControllerLayer:playStoryByChoice(storyid, onFinish)
    self.endChoice = true
    self:PlayStory(storyid, onFinish)
end

function StoryControllerLayer:ChangeBg(effect)
    if string.IsNullOrEmpty(self.WallPaper) then
        self.img_bg.gameObject:SetActive(false)
        return
    end

    self.img_bg.gameObject:SetActive(true)

    if effect == "fade" then
    elseif effect == "blind" then
    elseif string.IsNullOrEmpty(effect) then
        self:LoadBg()
    end
end

function StoryControllerLayer:LoadBg()
    if self.WallPaper == "black" then
        self.img_bg.gameObject:SetActive(false)
        self.nextBtnColor.color = Color(0, 0, 0, 0.5)
        return
    elseif self.WallPaper == "fullblack" then
        self.img_bg.gameObject:SetActive(false)
        self.nextBtnColor.color = Color(0, 0, 0, 1)
        return
    else
        self.nextBtnColor.color = Color(0, 0, 0, 1)
    end

    loadSprite(self.img_bg, string.format("storybg_%s", self.WallPaper), "" .. self.WallPaper, "StoryBg", nil, AsyncUI.action(function(image, message)

        self.WallPaper = "bg_001"
        loadSprite(self.img_bg, string.format("storybg_%s", self.WallPaper), "" .. self.WallPaper, "StoryBg")
    end, true, false))
end


function StoryControllerLayer:forceBlack( )
    self.forceBalckGo:SetActive(true)
end

function StoryControllerLayer:ChangeRoleImg(siJo)
    self.spriteRevision = (self.spriteRevision or 0) + 1
    local spriteRevision = self.spriteRevision
    self.img_char1.transform.localPosition = Vector3(0, 0, 0)
    self.img_char2.transform.localPosition = Vector3(0, 0, 0)

    for i, v in ipairs(self.char1_tws) do
        v:Kill()
    end
    table.Clear(self.char1_tws)

    local r1 = siJo.roles
    local r2 = siJo.roles2

    local isHaveLeft = not string.IsNullOrEmpty(self.Role_id1)
    local isHaveRight = not string.IsNullOrEmpty(self.Role_id2)
    local isShowLeft = false
    local isShowRight = false
    local isHideLeft = false
    local isHideRight = false
    local isNeedLoadLeft = false
    local isNeedLoadRight = false

    if (string.IsNullOrEmpty(r1) and string.IsNullOrEmpty(self.Role_id1)) then
        self.img_char1.gameObject:SetActive(false)
    end
    if (string.IsNullOrEmpty(r2) and string.IsNullOrEmpty(self.Role_id2)) then
        self.img_char2.gameObject:SetActive(false)
    end

    --出现了角色1
    if (string.IsNullOrEmpty(self.Role_id1) and not string.IsNullOrEmpty(r1)) then
        isShowLeft = true
        isHaveLeft = true
    end
    --出现了角色2
    if (string.IsNullOrEmpty(self.Role_id2) and not string.IsNullOrEmpty(r2)) then
        isShowRight = true
        isHaveRight = true
    end

    --消失了角色1
    if (not string.IsNullOrEmpty(self.Role_id1) and string.IsNullOrEmpty(r1)) then
        isHideLeft = true
        isHaveLeft = false
        self.Role_id1 = ""
    end

    --消失了角色2
    if (not string.IsNullOrEmpty(self.Role_id2) and string.IsNullOrEmpty(r2)) then
        isHideRight = true
        isHaveRight = false
        self.Role_id2 = ""
    end

    if not string.IsNullOrEmpty(r1) and self.Role_id1 ~= r1 then
        isNeedLoadLeft = true
    end

    if not string.IsNullOrEmpty(r2) and self.Role_id2 ~= r2 then
        isNeedLoadRight = true
    end

    --加载角色1
    if isNeedLoadLeft then
        self.img_char1.gameObject:SetActive(true)
        self.Role_id1 = r1
        loadSprite(self.img_char1, string.format("storyhero_%s", self.Role_id1), "" .. self.Role_id1, "StoryHero", AsyncUI.action(function(image, sprite)
            if self.spriteRevision ~= spriteRevision then return end

            self.img_char1.gameObject:SetActive(true)
            self.img_char1:SetNativeSize()
    end, true, false), AsyncUI.action(function(image, message)
            if self.spriteRevision ~= spriteRevision then return end

            self.img_char1.gameObject:SetActive(false)
    end, true, false))
    end

    if not string.IsNullOrEmpty(siJo.face) then
        local strs = string.split(siJo.face, "_")
        local pos = Vector3(tonumber(strs[2]), tonumber(strs[3]), 0)
        self.img_face1.transform.localPosition = pos

        self.img_face1.gameObject:SetActive(true)


        loadSprite(self.img_face1, string.format("storyhero_%s", self.Role_id1 .. "_" .. strs[1]),
            "" .. self.Role_id1 .. "_" .. strs[1],
            "StoryHero", AsyncUI.action(function(image, sprite)
            if self.spriteRevision ~= spriteRevision then return end

            self.img_face1:SetNativeSize()

            self.img_face1.gameObject:SetActive(true)
    end, true, false), AsyncUI.action(function(image, message)
            if self.spriteRevision ~= spriteRevision then return end

            self.img_face1.gameObject:SetActive(false)
    end, true, false))
    else
        self.img_face1.gameObject:SetActive(false)
    end

    --加载角色2
    if isNeedLoadRight then
        self.img_char2.gameObject:SetActive(true)
        self.Role_id2 = r2
        loadSprite(self.img_char2, string.format("storyhero_%s", self.Role_id2), "" .. self.Role_id2, "StoryHero", AsyncUI.action(function(image, sprite)
            if self.spriteRevision ~= spriteRevision then return end

            self.img_char2.gameObject:SetActive(true)
            self.img_char2:SetNativeSize()
    end, true, false), AsyncUI.action(function(image, message)
            if self.spriteRevision ~= spriteRevision then return end

            self.img_char2.gameObject:SetActive(false)
    end, true, false))
    end

    if not string.IsNullOrEmpty(siJo.face2) then
        local strs = string.split(siJo.face2, "_")
        local pos = Vector3(tonumber(strs[2]), tonumber(strs[3]), 0)
        self.img_face2.transform.localPosition = pos

        self.img_face2.gameObject:SetActive(true)

        loadSprite(self.img_face2, string.format("storyhero_%s", self.Role_id2 .. "_" .. strs[1]),
            "" .. self.Role_id2 .. "_" .. strs[1],
            "StoryHero", AsyncUI.action(function(image, sprite)
            if self.spriteRevision ~= spriteRevision then return end
            image:SetNativeSize()
            image.gameObject:SetActive(true)
        end, true, false))
    else
        self.img_face2.gameObject:SetActive(false)
    end

    local tw = nil
    --左边隐藏
    if isHideLeft then
        --右边的居中
        if isHaveRight then
            --左边往左隐藏
            self.rect_char1.anchoredPosition = Vector2(-348, 0)
            tw = self.rect_char1:DOAnchorPosX(-428, 0.2)
            table.insert(self.char1_tws, tw)

            self.img_char1.color = Color(1, 1, 1, 1)
            tw =
                self.img_char1:DOFade(0, 0.2):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.img_char1.gameObject:SetActive(false)
                    end, true, false)
                )
            )
            table.insert(self.char1_tws, tw)

            --右边的居中
            self.rect_char2.anchoredPosition = Vector2(180, 0)
            tw = self.rect_char2:DOAnchorPosX(0, 0.2)
            table.insert(self.char2_tws, tw)
        else
            self.img_char1.gameObject:SetActive(false)
        end
    end
    --右边隐藏
    if isHideRight then
        --左边的居中
        if isHaveLeft then
            --从中间直接消失
            --右边往右隐藏
            self.rect_char2.anchoredPosition = Vector2(348, 0)
            tw = self.rect_char2:DOAnchorPosX(428, 0.2)
            table.insert(self.char2_tws, tw)

            self.img_char2.color = Color(1, 1, 1, 1)
            tw =
                self.img_char2:DOFade(0, 0.2):OnComplete(
                funcToTweenAction(
                    AsyncUI.action(function()
                        self.img_char2.gameObject:SetActive(false)
                    end, true, false)
                )
            )
            table.insert(self.char2_tws, tw)

            --左边边的居中
            self.rect_char1.anchoredPosition = Vector2(-180, 0)
            tw = self.rect_char1:DOAnchorPosX(0, 0.2)
            table.insert(self.char1_tws, tw)
        else
            self.img_char2.gameObject:SetActive(false)
        end
    end

    --左边出现
    if isShowLeft and not isShowRight and not isHideRight then
        --出现在中间
        if not isHaveRight then
            --出现在左边
            self.rect_char1.anchoredPosition = Vector2(60, 0)
            tw = self.rect_char1:DOAnchorPosX(0, 0.2)
            table.insert(self.char1_tws, tw)

            self.img_char1.color = Color(1, 1, 1, 0)
            tw = self.img_char1:DOFade(1, 0.2)
            table.insert(self.char1_tws, tw)
        else
            --中间的右边移动到右边
            tw = self.rect_char2:DOAnchorPosX(348, 0.2)
            table.insert(self.char2_tws, tw)

            --左边的出现在左边
            self.rect_char1.anchoredPosition = Vector2(-328, 0)
            tw = self.rect_char1:DOAnchorPosX(-348, 0.2)
            table.insert(self.char1_tws, tw)

            self.img_char1.color = Color(1, 1, 1, 0)
            tw = self.img_char1:DOFade(1, 0.2)
            table.insert(self.char1_tws, tw)
        end
    end

    --右边出现
    if isShowRight and not isShowLeft and not isHideLeft then
        --出现在中间
        if not isHaveLeft then
            --出现在右边
            self.rect_char2.anchoredPosition = Vector2(60, 0)
            tw = self.rect_char2:DOAnchorPosX(0, 0.2)
            table.insert(self.char2_tws, tw)

            self.img_char2.color = Color(1, 1, 1, 0)
            tw = self.img_char2:DOFade(1, 0.2)
            table.insert(self.char2_tws, tw)
        else
            --中间的左边移动到左边
            tw = self.rect_char1:DOAnchorPosX(-348, 0.2)
            table.insert(self.char1_tws, tw)

            --右边的出现在右边
            self.rect_char2.anchoredPosition = Vector2(368, 0)
            tw = self.rect_char2:DOAnchorPosX(348, 0.2)
            table.insert(self.char2_tws, tw)

            self.img_char2.color = Color(1, 1, 1, 0)
            tw = self.img_char2:DOFade(1, 0.2)
            table.insert(self.char2_tws, tw)
        end
    end

    --左右一起出现
    if (isShowLeft and isShowRight) then
        --左边的出现在左边
        self.rect_char1.anchoredPosition = Vector2(-288, 0)
        tw = self.rect_char1:DOAnchorPosX(-348, 0.2)
        table.insert(self.char1_tws, tw)

        self.img_char1.color = Color(1, 1, 1, 0)
        tw = self.img_char1:DOFade(1, 0.2)
        table.insert(self.char1_tws, tw)

        --右边的出现在右边
        self.rect_char2.anchoredPosition = Vector2(288, 0)
        tw = self.rect_char2:DOAnchorPosX(348, 0.2)
        table.insert(self.char2_tws, tw)

        self.img_char2.color = Color(1, 1, 1, 0)
        tw = self.img_char2:DOFade(1, 0.2)
        table.insert(self.char2_tws, tw)
    end

    if siJo.order == "shock" then
        self:ShakeImg(true)
    elseif siJo.order == "fadeout" then
        self.img_char1.color = Color(1, 1, 1, 1)
        tw =
            self.img_char1:DOFade(0, 0.2):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.img_char1.gameObject:SetActive(false)
                end, true, false)
            )
        )
        table.insert(self.char1_tws, tw)
        self.Role_id1 = ""
    elseif siJo.order == "left" then
        tw =
            self.rect_char1:DOAnchorPosX(self.rect_char1.anchoredPosition.x - 1280, 0.3):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.img_char1.gameObject:SetActive(false)
                end, true, false)
            )
        )
        table.insert(self.char1_tws, tw)
        self.Role_id1 = ""
    elseif siJo.order == "right" then
        tw =
            self.rect_char1:DOAnchorPosX(self.rect_char1.anchoredPosition.x + 1280, 0.3):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.img_char1.gameObject:SetActive(false)
                end, true, false)
            )
        )
        table.insert(self.char1_tws, tw)
        self.Role_id1 = ""
    end

    if siJo.order2 == "shock" then
        self:ShakeImg(false)
    elseif siJo.order2 == "fadeout" then
        self.img_char2.color = Color(1, 1, 1, 1)
        tw =
            self.img_char2:DOFade(0, 0.2):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.img_char2.gameObject:SetActive(false)
                end, true, false)
            )
        )
        table.insert(self.char2_tws, tw)
        self.Role_id2 = ""
    elseif siJo.order2 == "left" then
        tw =
            self.rect_char2:DOAnchorPosX(self.rect_char2.anchoredPosition.x - 1280, 0.3):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.img_char2.gameObject:SetActive(false)
                end, true, false)
            )
        )
        table.insert(self.char2_tws, tw)
        self.Role_id2 = ""
    elseif siJo.order2 == "right" then
        tw =
            self.rect_char2:DOAnchorPosX(self.rect_char2.anchoredPosition.x + 1280, 0.3):OnComplete(
            funcToTweenAction(
                AsyncUI.action(function()
                    self.img_char2.gameObject:SetActive(false)
                end, true, false)
            )
        )
        table.insert(self.char2_tws, tw)
        self.Role_id2 = ""
    end
end

function StoryControllerLayer:ChangeRoleLight(siJo)
    self.img_char1.color = Color(0.4, 0.4, 0.4)
    self.img_char2.color = Color(0.4, 0.4, 0.4)
    self.img_face1.color = Color(0.4, 0.4, 0.4)
    self.img_face2.color = Color(0.4, 0.4, 0.4)

    if self.Role_now == "all" then
        self.img_char1_holo.gameObject:SetActive(false)

        self.img_char1.color = Color(1, 1, 1)
        self.img_face1.color = Color(1, 1, 1)

        self.img_char2_holo.gameObject:SetActive(false)

        self.img_char2.color = Color(1, 1, 1)
        self.img_face2.color = Color(1, 1, 1)

        return
    end

    if self.Role_now ~= nil and self.Role_now ~= "" then
        local light = false
        local lightLeft = true
        if self.Role_id1 == self.Role_id2 then
            local arr = string.split(self.Role_now, "#")
            if #arr > 0 then
                light = true
                
                if #arr == 1 then
                    lightLeft = true
                else
                    if arr[2] == "R" then
                        lightLeft = false
                    else
                        lightLeft = true
                    end
                end
            end
        else
            if self.Role_id1 == self.Role_now then
                light = true
                lightLeft = true
            elseif self.Role_id2 == self.Role_now then
                light = true
                lightLeft = false
            end
        end
        if light then
            if lightLeft then
                

                self.img_char1.color = Color(1, 1, 1)
                self.img_face1.color = Color(1, 1, 1)
                self.fg1:SetSiblingIndex(self.sibling2)
                self.fg2:SetSiblingIndex(self.sibling1)
            else
                

                self.img_char2.color = Color(1, 1, 1)
                self.img_face2.color = Color(1, 1, 1)
                self.fg1:SetSiblingIndex(self.sibling1)
                self.fg2:SetSiblingIndex(self.sibling2)
            end
        end
    end

    self.img_char1_holo.gameObject:SetActive(false)
    self.img_char2_holo.gameObject:SetActive(false)
    if siJo.order == "tel" then
        self.img_char1_holo.gameObject:SetActive(true)
        self.img_char1_holo.sprite = self.img_char1.sprite
        self.img_char1_holo:SetNativeSize()
        self.img_char1.color = Color(148, 193, 255, 255)
        self.img_face1.color = Color(148, 193, 255, 255)
    end

    if siJo.order2 == "tel" then
        self.img_char2_holo.gameObject:SetActive(true)
        self.img_char2_holo.sprite = self.img_char2.sprite
        self.img_char2_holo:SetNativeSize()
        self.img_char2.color = Color(148, 193, 255, 255)
        self.img_face2.color = Color(148, 193, 255, 255)
    end
end

function StoryControllerLayer:ChangeName()
    if not string.IsNullOrEmpty(self.Role_name) then
        local username = GBLua.Instance():getUserName()
        self.Role_name = string.gsub(self.Role_name, "{player}", username)
        self.go_nameBg:SetActive(true)
    else
        self.go_nameBg:SetActive(false)
    end
    self.tex_name.text = self.Role_name
end

function StoryControllerLayer:ChangeDialog()
    self.go_talkBox:SetActive(true)
    self.go_talkBox.transform.localPosition = Vector3(0, -244, 0)
    local username = GBLua.Instance():getUserName()
    
    self.Dialog = string.gsub(self.Dialog, "{player}", username)
    self.storylist:Add(self.Role_name .. "|" .. self.Dialog)

    if self.tw_content ~= nil then
        self.tw_content:Kill()
        self.tw_content = nil
    end

    self.tex_content.text = ""
    self.go_next:SetActive(false)
    self.tw_content =
        self.tex_content:DOText(self.Dialog, 0.02 * #self.Dialog):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                self.go_next:SetActive(true)
                self.tw_content = nil
            end, true, false)
        )
    )
end

function StoryControllerLayer:HideDialog( )
    if self.tw_content ~= nil then
        self.tw_content:Kill()
        self.tw_content = nil
    end

    self.go_talkBox:SetActive(false)
end

function StoryControllerLayer:RefeshScene()
    local sEvent = self.story_now.contents[self.story_event_played_id + 1]

    if sEvent.bgm=="stop" then
        SoundUtil.instance():stopBGM(1.6)
    else
        if not string.IsNullOrEmpty(sEvent.bgm) then
            local arr = string.split(sEvent.bgm, "_")
            local time = 0.8
            if arr[1] == "infast" or arr[1] == "outfast" then
                time = 0.15
            elseif arr[1] == "outslow" then
                time = 1.6
            elseif arr[1] == "inslow" then
                time = 0.8
            end
            if arr[2] == nil then
                SoundUtil.instance():stopBGM(time)
            else
                SoundUtil.instance():playBGM(arr[2], time)
            end

            -- LG.GB.ChangeBGM(sEvent.bgm)
        end
    end

    if sEvent.wallpaper ~= self.WallPaper then
        self.WallPaper = sEvent.wallpaper
        self:ChangeBg(sEvent.switch)
    end

    self:ChangeRoleImg(sEvent)

    if sEvent.role_id ~= nil and sEvent.role_id ~= "" then
        local roles = string.split(sEvent.role_id, "|")
        if #roles == 2 then
            self.Role_now = "all"
        else
            self.Role_now = sEvent.role_id
        end
    else
        self.Role_now = sEvent.role_id
    end

    self:ChangeRoleLight(sEvent)

    --更换对话名
    if (sEvent.role_name ~= self.Role_name) then
        self.Role_name = sEvent.role_name
        self:ChangeName()
    end

    --隐藏对话框
    if (string.IsNullOrEmpty(sEvent.dialog)) then
        --更换对话内容
        self.Dialog = ""
        self:HideDialog()
    elseif sEvent.dialog ~= self.Dialog then
        self.Dialog = sEvent.dialog
        self:ChangeDialog()
    end

    if not string.IsNullOrEmpty(sEvent.effect) then
        local strs = string.split(sEvent.effect, ":")

        --震动
        if strs[1] == "shock" then
            if strs[2] == "all" then
                ShakeManager.ShakeObj(self.transform.gameObject, 0.3, 0, 0.2)
            elseif strs[2] == "blank" then
                ShakeManager.ShakeObj(self.go_talkBox, 0.3, 1, 0.2)
            end
        elseif strs[1] == "nickname" then
            self.Dialog = strs[2]
            self:ShowNickNameBoard()
        end
    end
end

function StoryControllerLayer:OnSkipClick(go)
    self.skipBtn.gameObject:SetActive(false)
    self:FinishStory()
end

function StoryControllerLayer:OnNextClickDown(go)
    self.isAutoNow = false
    self.AutoBtnImg:SetActive(false)

    local bool = self:getTutoState()
    self.skipBtn.gameObject:SetActive(bool)
    self.AutoBtn.gameObject:SetActive(bool)
    self.LogBtn.gameObject:SetActive(bool)

    if self.tw_content ~= nil then
        self.tw_content:Kill()
        self.tw_content = nil
        self.tex_content.text = self.Dialog
        self.go_next:SetActive(true)
        return
    end

    self:OnNextClick()
end

function StoryControllerLayer:OnNextClick()
    local sEvent = self.story_now.contents[self.story_event_played_id + 1]

    if not string.IsNullOrEmpty(sEvent.effect) then
        local strs = string.split(sEvent.effect, ":")
        if strs[1] == "select" then
            self:ShowSelect(strs[2])
            return
        end
    end

    if self.story_event_played_id < #self.story_now.contents - 1 then
        if sEvent.nextid ~= 0 and sEvent .nextid ~= nil then
            self.story_event_played_id = sEvent.nextid
            self.story_event_played_id = self.story_event_played_id - 1
        else
            self.story_event_played_id = self.story_event_played_id + 1
        end
        self:RefeshScene()
    else
        self:FinishStory()
    end
end

function StoryControllerLayer:getTutoState()
    -- return TutoMgr.CurrentStep == nil
    return not (GBIns.nickname == nil or GBIns.nickname == "")
end

function StoryControllerLayer:ShowPV()
    return
end

function StoryControllerLayer:FinishStory()
    if self.isFinishStory then
        DD.CanClickBackBtn=true;
        return
    end

    self.isFinishStory = true

    if self.tw_cover ~= nil then
        self.tw_cover:Kill()
    end

    self.img_cover.gameObject:SetActive(true)
    self.img_cover.color = Color(0, 0, 0, 0)
    self.tw_cover =
        self.img_cover:DOFade(1, 0.4):OnComplete(
        funcToTweenAction(
            AsyncUI.action(function()
                if self.endChoice == nil then
                    if self.story_now.Id == 75 then
                        self:ShowPV()
                    end
    
                    self:Show(false)
    
                    SoundUtil.instance():playBGM(self.lastBGM)
    
                    if (self.finFunc ~= nil) then
                        self.finFunc()
                        self.finFunc = nil
                    -- BattleController.ShowAllClider(true);
                    end
    
                    if self.onAllfinish ~= nil then
                        self.onAllfinish()
                        DD.CanClickBackBtn=true;
                        destroy(self.gameObject)
                        self.onAllfinish = nil
                    end
                else
                    self.finFunc(AsyncUI.action(function()
                        self:Show(false)
                        SoundUtil.instance():playBGM(self.lastBGM)

                        self.onAllfinish()
                        DD.CanClickBackBtn=true;
                        destroy(self.gameObject)
                        self.onAllfinish = nil
                    end, true, false))
                end
            end, true, false)
        )
    )
end

function StoryControllerLayer:ShowAllLog()
    -- self.index = 1
    local storyCount = self.storylist:Count()
    local nowItemCount = self.talkItems:Count()
    local to = nowItemCount
    if storyCount < to then
        to = storyCount
    end
    for i = 1, to do
        local tb = self.talkItems[i]
        tb.gameObject:SetActive(true)
        tb:SetItem(self.storylist[i])
    end

    if storyCount <= nowItemCount then
        return
    end

    for i = to + 1, storyCount do
        local tb = self:GetItem()
        tb:SetItem(self.storylist[i])
        tb.gameObject:SetActive(true)
        -- self.index = self.index + 1
    end
    -- for i = 1, self.storylist:Count() do
    --     self.talkItems[i].gameObject:SetActive(true)
    -- end
    -- if self.co_talkItemAsyn then
    --     coroutine.stop(self.co_talkItemAsyn)
    --     self.co_talkItemAsyn=nil;
    -- end
    -- self.co_talkItemAsyn = coroutine.start(handler(self, self.TalkItemAsyn))
end

function StoryControllerLayer:TalkItemAsyn( )
    for i = 1, self.storylist:Count() do
        self.talkItems[i].gameObject:SetActive(true)
        -- coroutine.step(1)
    end
end

function StoryControllerLayer:CloseAllStorylist( )
    for i=1,self.talkItems:Count() do
        self.talkItems[i].gameObject:SetActive(false)
    end
end

function StoryControllerLayer:GetItem(index)
    -- for i = index, self.talkItems:Count() do
    --     if not self.talkItems[i].gameObject.activeSelf then
    --         self.talkItems[i].gameObject:SetActive(false)
    --         return self.talkItems[i]
    --     end
    -- end
    local go = newObject(self.go_talkItem)
    go.transform:SetParent(self.go_talkItem.transform.parent, false)
    go:SetActive(false)
    local tb = TalkItem:New(go)
    self.talkItems:Add(tb)
    return tb
end

function StoryControllerLayer:onUpdate()
    if self.isAutoNow then
        self.Timer = self.Timer + Time.deltaTime
        if (self.Timer > 0.06 * #self.Dialog) then
            self:OnNextClick()
            self.Timer = 0
        end
    end
end

function StoryControllerLayer:ClearGC()
    self.char1_tws = {};
    self.char2_tws = {};
    self.str2 = {};
    self.str_select:Clear()
    self.tex_select:Clear()
    self.storylist:Clear()
end


AsyncUI.install(StoryControllerLayer, "ControllerLayer.StoryControllerLayer", 4, true)
return StoryControllerLayer
