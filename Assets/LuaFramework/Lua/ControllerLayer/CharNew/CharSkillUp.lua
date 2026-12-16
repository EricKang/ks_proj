local CharSkillUp = {}

CharSkillUp.__index = CharSkillUp

local SkillUpLvItem = import(".SkillUpLvItem")
local SkillUpChooseItem = import(".SkillUpChooseItem")
local SkillUpStaticItem = import(".SkillUpStaticItem")
local SkillGetPopBox = import(".SkillGetPopBox")
local UltSkillItem = import(".UltSkillItem")

local ItemDic = require "Config.ItemDic"

local NewTalentConfig = require "Config.NewTalentConfig"

function CharSkillUp:New(go, charController,hidefg,showfg)
    local self = {}
    setmetatable(self, CharSkillUp)

    self.gameObject = go
    self.transform = go.transform
    self.hidefg = hidefg
    self.showfg = showfg
    self.charController = charController
    -- self.hero_info = hinfo

    self:InitUI()

    self:Show(false)
    return self
end

function CharSkillUp:InitUI()
    --二级确认框
    self.skillGetPopBox =
        SkillGetPopBox:New(
        self.transform:Find("SkillGetPopBox").gameObject,
        function(isEnough)
            if isEnough then
                self:OnSkillActiveClick()
            else
                --道具不足
                PopBox:ShowPopID(20033)
            end
        end,
        self.charController
    )

    self.normalPage = self.transform:Find("normalPage")
    self.normalPageGo = self.normalPage.gameObject
    self.ultPage = self.transform:Find("ultPage")
    self.ultPageGo = self.ultPage.gameObject

    --技能升级
    self.lvItems = {}
    for i = 1, 3 do
        local go = self.normalPage:Find("Viewport/Content/normalPage/SkillUpLvItem" .. i).gameObject
        local sui =
            SkillUpLvItem:New(
            go,
            function()
                -- body
                self:UnLockSkillLv()
            end
        )
        table.insert(self.lvItems, sui)
    end


    --固定技能
    self.staticItems = {}
    for i = 1, 3 do
        local go = self.normalPage:Find("Viewport/Content/normalPage/SkillUpStaticItem" .. i).gameObject
        local sui =
            SkillUpStaticItem:New(
            go,
            function()
                -- body
                self:UnLockSkillLv()
            end,function (  )
                self:ShowPopBox()
            end
        )
        table.insert(self.staticItems, sui)
    end

    self.rect_tr=self.normalPage:Find("Viewport/Content"):GetComponent("RectTransform")
    self.img_bar=self.normalPage:Find("Viewport/Content/normalPage/dnabar"):GetComponent("Image")
    self.img_bar.fillAmount=0;
    self.rect_tr.anchoredPosition =Vector2(-633,264);

    --技能选择
    self.chooseItems = {}
    for i = 1, 6 do
        local go = self.normalPage:Find("Viewport/Content/normalPage/SkillUpChooseItem" .. i).gameObject
        local sui =
            SkillUpChooseItem:New(
            go,
            i,
            function(sci)
                -- body
                if CANCLICK then
                    self:UnlockSkillEff(sci)
                end
            end,
            function(idx, sci)
                -- bodys
                if CANCLICK then
                    self:OnSetChooseMid(idx, sci)
                end
            end,function (  )
                self:ShowPopBox()
            end
        )
        table.insert(self.chooseItems, sui)
    end
    
    self.btnActive = self.transform:Find("rightbg/btns/skillUpBtn"):GetComponent("JButton")
    self.btnActive:SetOnClickLuaCallback(
        function()
            self:ShowPopBox()
        end
    )
    
    self.CantActiveBtn = self.transform:Find("rightbg/btns/CantSkillBtn"):GetComponent("JButton")
    self.CantActiveBtn:SetOnClickLuaCallback(
        function()
            --以达到最大等级
            if not CANCLICK then
                return
            end
            PopBox:ShowPopID(20030)
        end
    )

    self.go_btns=self.transform:Find("rightbg/btns").gameObject;

    --大招
    self.ultSkillItems = {}
    for i = 1, 6 do
        local pp = UltSkillItem:New(self.ultPage:Find("ult" .. i), i, handler(self, self.onUltSkillClick))
        table.insert(self.ultSkillItems, pp)
    end

    self.normalUnSelect = self.transform:Find("rightbg/btnNormal/unselect").gameObject
    self.normalSelect = self.transform:Find("rightbg/btnNormal/select").gameObject
    self.ultUnSelect = self.transform:Find("rightbg/btnUlt/unselect").gameObject
    self.ultSelect = self.transform:Find("rightbg/btnUlt/select").gameObject

    self.transform:Find("rightbg/btnNormal"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.openNormalPage))
    self.transform:Find("rightbg/btnUlt"):GetComponent("JButton"):SetOnClickLuaCallback(handler(self, self.openUltPage))
    self.img_hero = self.transform:Find("rightbg/hero_icon"):GetComponent("Image")
 



    --记录位置
    self.InitPos = {}

    --升级技能
    table.insert(self.InitPos, self.lvItems[1].transform.localPosition)
    table.insert(self.InitPos, self.lvItems[2].transform.localPosition)
    table.insert(self.InitPos, self.lvItems[3].transform.localPosition)
    table.insert(self.InitPos, Vector3.zero)
    table.insert(self.InitPos, self.chooseItems[1].transform.localPosition)
    table.insert(self.InitPos, self.chooseItems[2].transform.localPosition)
    table.insert(self.InitPos, self.chooseItems[3].transform.localPosition)
    table.insert(self.InitPos, self.chooseItems[4].transform.localPosition)
    table.insert(self.InitPos, self.chooseItems[5].transform.localPosition)
    table.insert(self.InitPos, self.chooseItems[6].transform.localPosition)

    self:openNormalPage()
end

function CharSkillUp:openNormalPage()
    if CANCLICK then
        self.selectUlt = nil
        self.pageTag = 1
        self.normalPageGo:SetActive(true)
        self.ultPageGo:SetActive(false)
        self.normalUnSelect:SetActive(false)
        self.normalSelect:SetActive(true)
        self.ultUnSelect:SetActive(true)
        self.ultSelect:SetActive(false)
        self.go_btns:SetActive(true)
    end
end

function CharSkillUp:openUltPage()
    if CANCLICK then
        self.selectUlt = nil
        self.pageTag = 2
        self.normalPageGo:SetActive(false)
        self.ultPageGo:SetActive(true)
        self.normalUnSelect:SetActive(true)
        self.normalSelect:SetActive(false)
        self.ultUnSelect:SetActive(false)
        self.ultSelect:SetActive(true)
        self.go_btns:SetActive(false)
    end
end

function CharSkillUp:ShowSkillHero(hid,skinid)
      self.hid = hid
      self.skinid = skinid
      local skin =""
      if self.skinid>0 then
          skin = "_"..self.skinid
      end
      local fgName = self.hid..skin

      self.img_hero.sprite =LG.AssetMgr.LoadAbSprite("herolist_mid_" .. self.hid.. skin, "mid_" .. self.hid .. skin,"HeroList");
end

function CharSkillUp:ShowPopBox()
    if not CANCLICK then
        return
    end

    local hInfo = self.HInfo
    local level = hInfo.skill_level2 + 1
    local NewTalent = NewTalentConfig.instance():getCfgWithId(self.HInfo.hid)
    local nti = NewTalent.Talent[level]

    self.skillGetPopBox:SetInfo(self.HInfo.hid, nti)
end

function CharSkillUp:leftmove(x)

    do return end

    self.lvItems[1].transform.localPosition = self.InitPos[1] + Vector3(1.1 * x, 0, 0)
    self.lvItems[2].transform.localPosition = self.InitPos[2] + Vector3(0.6 * x, 0, 0)
    self.lvItems[3].transform.localPosition = self.InitPos[3] + Vector3(0.3 * x, 0, 0)
    self.chooseItems[1].transform.localPosition = self.InitPos[5] + Vector3(1.1 * x, 0, 0)
    self.chooseItems[2].transform.localPosition = self.InitPos[6] + Vector3(1.1 * x, 0, 0)
    self.chooseItems[3].transform.localPosition = self.InitPos[7] + Vector3(0.6 * x, 0, 0)
    self.chooseItems[4].transform.localPosition = self.InitPos[8] + Vector3(0.6 * x, 0, 0)
    self.chooseItems[5].transform.localPosition = self.InitPos[9] + Vector3(0.3 * x, 0, 0)
    self.chooseItems[6].transform.localPosition = self.InitPos[10] + Vector3(0.3 * x, 0, 0)
end

function CharSkillUp:returninit()
    self.lvItems[1].transform.localPosition = self.InitPos[1]
    self.lvItems[2].transform.localPosition = self.InitPos[2]
    self.lvItems[3].transform.localPosition = self.InitPos[3]
    self.chooseItems[1].transform.localPosition = self.InitPos[5]
    self.chooseItems[2].transform.localPosition = self.InitPos[6]
    self.chooseItems[3].transform.localPosition = self.InitPos[7]
    self.chooseItems[4].transform.localPosition = self.InitPos[8]
    self.chooseItems[5].transform.localPosition = self.InitPos[9]
    self.chooseItems[6].transform.localPosition = self.InitPos[10]
    if self.gameObject.activeSelf then
        self.hidefg()
    else
        self.showfg(false)
    end
end

function CharSkillUp:RefeshInfo(isfirstIn)
    if self.HInfo == nil then
        return
    end
    self.selectUlt = nil
    local hInfo = self.HInfo

    local NewTalent = NewTalentConfig.instance():getCfgWithId(self.HInfo.hid)

    --最大普通技能的等级
    local maxNormalLv = #NewTalent.selectSkill + #NewTalent.staticSkill
    --最大大招技能的等级
    local maxFlnalLv = #NewTalent.finalSkil

    --选择技能等级
    local selectSkillLv = 0
    if hInfo.skill_level2 > 5 then
        selectSkillLv = 3
    elseif hInfo.skill_level2 > 3 then
        selectSkillLv = 2
    elseif hInfo.skill_level2 > 1 then
        selectSkillLv = 1
    end
    --固定技能等级
    local staticSkillLv = 0
    if hInfo.skill_level2 > 4 then
        staticSkillLv = 3
    elseif hInfo.skill_level2 > 2 then
        staticSkillLv = 2
    elseif hInfo.skill_level2 > 0 then
        staticSkillLv = 1
    end
    --固定技能
    for i = 1, #self.staticItems do
        self.staticItems[i]:SetInfo(hInfo, NewTalent.staticSkill[i])
    end
    --设置层级（所有都没有解锁）
    for i = 1, #self.staticItems do
        self.staticItems[i]:SetLockState(0)
    end

    --选择技能
    for i = 1, #self.lvItems do
        self.lvItems[i]:SetInfo(hInfo, NewTalent.selectSkill[i])
    end
    --设置层级（所有都没有解锁）
    for i = 1, #self.lvItems do
        self.lvItems[i]:SetLockState(0)
    end

    local normalSkill = hInfo.skill_level2
    if normalSkill > maxNormalLv then
        normalSkill = maxNormalLv
    end
    for i = 1, normalSkill do
        if math.fmod(i, 2) == 0 then
            --选择技能
            --已经解锁的天赋
            self.lvItems[math.ceil(i / 2)]:SetLockState(2)
        else
            --静态技能
            --已经解锁的天赋
            self.staticItems[math.ceil(i / 2)]:SetLockState(2)
        end
    end
    if hInfo.skill_level2 < maxNormalLv then
        normalSkill = normalSkill + 1
        if normalSkill > maxNormalLv then
            normalSkill = maxNormalLv
        end
        if math.fmod(normalSkill, 2) == 0 then
            --选择技能
            --已经解锁的天赋
            self.lvItems[math.ceil(normalSkill / 2)]:SetLockState(1)
        else
            --静态技能
            --已经解锁的天赋
            self.staticItems[math.ceil(normalSkill / 2)]:SetLockState(1)
        end
    end

    --选择天赋全部未学习
    for i = 1, #self.chooseItems do
        self.chooseItems[i]:SetLockState(0)
    end
    --开放的选择天赋未学习
    for i = 1, selectSkillLv * 2 do
        self.chooseItems[i]:SetLockState(1)
    end
    --刷新图标
    for i = 1, #self.chooseItems do
        local idx = math.ceil(i / 2)
        self.chooseItems[i]:SetInfo(hInfo, NewTalent.choiceSkill[i], NewTalent.selectSkill[idx].unlock_id)
    end

    --判断所有天赋
    self:CheckChooseItemLock(hInfo.skillid1)
    self:CheckChooseItemLock(hInfo.skillid2)
    self:CheckChooseItemLock(hInfo.skillid3)

    for k, v in pairs(self.ultSkillItems) do
        v:refreshMe(self.HInfo, NewTalent.finalSkil[k])
    end

    self.btnActive.gameObject:SetActive(not (self.HInfo.skill_level2 >= maxNormalLv))
    self.CantActiveBtn.gameObject:SetActive(self.HInfo.skill_level2 >= maxNormalLv)



    if isfirstIn==true then

        local time1=0.5;
        local time2=1;

        local lvNow=hInfo.skill_level2;
        if lvNow==0 then
            --self.img_bar.fillAmount=0;
            --self.rect_tr.anchoredPosition =Vector2(-633,264);

            local x=-633;
            self.rect_tr.transform:DOAnchorPosX(x,time1);
            local num=0;
            self.img_bar:DOFillAmount(num, time2)
        elseif lvNow==1 then
            --self.img_bar.fillAmount=0.162;
            --self.rect_tr.anchoredPosition =Vector2(-633,264);

            local x=-633;
            self.rect_tr.transform:DOAnchorPosX(x,time1);
            local num=0.162;
            self.img_bar:DOFillAmount(num, time2)
        elseif lvNow==2 then
            --self.img_bar.fillAmount=0.289;
            --self.rect_tr.anchoredPosition =Vector2(-969,264);

            local x=-969;
            self.rect_tr.transform:DOAnchorPosX(x,time1);
            local num=0.289;
            self.img_bar:DOFillAmount(num, time2)
        elseif lvNow==3 then
            --self.img_bar.fillAmount=0.39;
            --self.rect_tr.anchoredPosition =Vector2(-1391,264);

            local x=-1391;
            self.rect_tr.transform:DOAnchorPosX(x,time1);
            local num=0.39;
            self.img_bar:DOFillAmount(num, time2)
        elseif lvNow==4 then
            --self.img_bar.fillAmount=0.521;
            --self.rect_tr.anchoredPosition =Vector2(-1764,264);

            local x=-1764;
            self.rect_tr.transform:DOAnchorPosX(x,time1);
            local num=0.521;
            self.img_bar:DOFillAmount(num, time2)
        elseif lvNow==5 then
            --self.img_bar.fillAmount=0.636;
            --self.rect_tr.anchoredPosition =Vector2(-2152,264);

            local x=-2152;
            self.rect_tr.transform:DOAnchorPosX(x,time1);
            local num=0.636;
            self.img_bar:DOFillAmount(num, time2)
        elseif lvNow==6 then
            --self.img_bar.fillAmount=0.779;
            --self.rect_tr.anchoredPosition =Vector2(-2152,264);

            local x=-2152;
            self.rect_tr.transform:DOAnchorPosX(x,time1);
            local num=0.779;
            self.img_bar:DOFillAmount(num, time2)
        end

    end

end

function CharSkillUp:SetHeroInfo(info)
    self.HInfo = info
    self:RefeshInfo(true)
end
function CharSkillUp:Show(bool)
    self.gameObject:SetActive(bool)
       if self.hidefg~=nil then
          self.hidefg()
       end
end

function CharSkillUp:RefreshSpine()
        self.showfg(false)
end

function CharSkillUp:OnSetChooseMid(idx, sci)
    self.lvItems[idx]:SetSkill(sci)
end

function CharSkillUp:UnLockSkillLv()
    GBIns:heroUnlockSkill2(
        self.HInfo.hid,
        function()
            -- body
            self:RefeshInfo(true)
        end,
        function()
            -- body
            logError("技能升级失败")
        end
    )
end

function CharSkillUp:onUltSkillClick(pp)
    if CANCLICK then
        self.selectUlt = pp
        local hInfo = self.HInfo
        local NewTalent = NewTalentConfig.instance():getCfgWithId(self.HInfo.hid)
        local nti = NewTalent.finalSkil[pp.idx]

        self.skillGetPopBox:SetInfo(self.HInfo.hid, nti)
    end
end

function CharSkillUp:unlockUltSkill()
    GBIns:unlockHeroUltSkill(
        self.HInfo.hid,
        self.selectUlt.idx + 6,
        function()
            self.selectUlt:refreshMe(self.HInfo, self.selectUlt.sjo)
        end,
        NOP
    )
end

function CharSkillUp:UnlockSkillEff(suci)
    GBIns:heroChooseSkill2(
        self.HInfo.hid,
        suci.skillID,
        suci.FatherID,
        function()
            -- body
            self:RefeshInfo()
        end,
        function()
            -- body
            logError("技能选择失败")
        end
    )
end

function CharSkillUp:OnSkillActiveClick()
    if not CANCLICK then
        return
    end

    -- if self.ultItems.IsMax then
    --     PopBox:ShowPopID(20030)
    --     do
    --         return
    --     end
    -- end
    if self.pageTag == 1 then
        --静态技能
        for i = 1, #self.lvItems do
            if self.staticItems[i].State == 1 then
                self.staticItems[i]:OnBtnClick()
                do
                    return
                end
            end
        end
    
        --小技能
        for i = 1, #self.lvItems do
            if self.lvItems[i].State == 1 then
                self.lvItems[i]:OnBtnClick()
                do
                    return
                end
            end
        end
    else
        self:unlockUltSkill()
    end

    -- --大招
    -- self.ultItems:OnBtnClick()
end

function CharSkillUp:CheckChooseItemLock(skillid)
    for i = 1, #self.chooseItems do
        if self.chooseItems[i].skillID == skillid and skillid ~= 0 then
            self.chooseItems[i]:SetLockState(2)
            local idx = math.floor((i - 1) / 2) + 1
            self.lvItems[idx]:SetLockState(3)
        end
    end
end

return CharSkillUp
