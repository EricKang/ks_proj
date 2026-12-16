local BattleHeroInfo = {}
BattleHeroInfo.__index = BattleHeroInfo
local BuffIcon = import ".BuffIcon"
local BattleHeadSkillItem = import ".BattleHeadSkillItem"
local CharSkillItem = import ".CharSkillItem"
local UnitConfig = import "....Config.UnitConfig"
local DressConfig = import "Config.DressConfig"
local EventDispatcher = import("....Common.EventDispatcher")
local GBLua = require("Entity.GBLua")
local SkillConfig = import("Config.SkillConfig")

function BattleHeroInfo:New(bs, _go)
    -- body
    local self = {}
    setmetatable(self, BattleHeroInfo)

    self.gameObject = _go
    self.transform = _go.transform
    local tr = _go.transform

    self.battleScene = bs

     self.buffIcons = {}
     self.ShowList_Buff = {}
     self.buffitem= tr:Find("Base/BuffList/Mask/List/BuffIcon1").gameObject
     self.SCView = tr:Find("Base/BuffList"):GetComponent("SuperScrollViewController")
     --local bi = BuffIcon:New(bs, g, handler(self, self.ShowBuffInfo))
     --g:SetActive(false)
    --[[for i = 1, 5 do
        local g = tr:Find("Base/buffs/BuffIcon" .. i).gameObject
       
        table.insert(self.buffIcons, bi)
    
    end
    --]]

    self:refreshScroll()


    self.rskills = {}

    self.btn_close = self.transform:Find("bg"):GetComponent("JButton")
    self.btn_close:SetOnClickLuaCallback(handler(self, self.OnCloseClick))

    self.img_element = self.transform:Find("element"):GetComponent("Image")
    self.img_job = self.transform:Find("jobIcon"):GetComponent("Image")
    self.tex_job = self.transform:Find("job"):GetComponent("Text")

    self.go_lizhuangNull = self.transform:Find("Base/dress_null").gameObject
    self.lizhuang_name = self.transform:Find("Base/dress/title"):GetComponent("Text")
    self.go_lizhuang = self.transform:Find("Base/dress").gameObject
    self.lizhuangImg = self.transform:Find("Base/dress/d"):GetComponent("Image")
    self.lizhuangText = self.transform:Find("Base/dress/content/Mask/List/mianinfo/desc"):GetComponent("Text")

    self.lizhuang_name_my = self.transform:Find("Base/dress_my/title"):GetComponent("Text")
    self.go_lizhuang_my = self.transform:Find("Base/dress_my").gameObject
    self.go_lizhuang_my_lock = self.transform:Find("Base/dress_my/lock").gameObject
    self.lizhuangImg_my = self.transform:Find("Base/dress_my/d"):GetComponent("Image")
    self.lizhuangText_my = self.transform:Find("Base/dress_my/content/Mask/List/mianinfo/desc"):GetComponent("Text")


    self.name = self.transform:Find("Base/name"):GetComponent("Text")
    self.lv = self.transform:Find("Base/Lv"):GetComponent("Text")

    self.img_head = self.transform:Find("Base/headbg/img"):GetComponent("Image")

    self.img_hp = self.transform:Find("Base/hp/hpBg/cover"):GetComponent("Image")
    self.tex_hp = self.transform:Find("Base/hp/num"):GetComponent("Text")

    self.beidong = self.transform:Find("Base/beidong"):GetComponent("Text")
    self.go_enemyDesc = self.transform:Find("Base/enemyInfo").gameObject
    self.desc = self.transform:Find("Base/enemyInfo/info"):GetComponent("Text")

    self.go_buff = self.transform:Find("Base/buffInfo").gameObject
    self.buff = self.transform:Find("Base/buffInfo/info/content/list/buff"):GetComponent("Text")
    self.buffName1 = self.transform:Find("Base/buffInfo/buffName1"):GetComponent("Text")
    self.buffName2 = self.transform:Find("Base/buffInfo/buffName2"):GetComponent("Text")

    self.tex_attrs = {}
    self.tex_arrow = {}
    for i = 1, 4 do
        local attr_num = self.transform:Find("Base/attr" .. tostring(i) .. "/num"):GetComponent("Text")
        local attr_arrow = self.transform:Find("Base/attr" .. tostring(i) .. "/arrow"):GetComponent("Image")
        table.insert(self.tex_attrs, attr_num)
        table.insert(self.tex_arrow, attr_arrow)
    end

    self.tex_atk = self.transform:Find("Base/attr1/t"):GetComponent("Text")

    self.img_move = self.transform:Find("Base/Move/img"):GetComponent("Image")
    self.img_atk = self.transform:Find("Base/Atk/img"):GetComponent("Image")

    self.tags = {}
    for i = 1, 3 do
        local t = self.transform:Find(string.format("Base/Tag%d/t", i)):GetComponent("Text")
        table.insert(self.tags, t)
        t.transform.parent.gameObject:SetActive(false)
    end

    self.skills = {}
    local s1g = self.transform:Find("Skill/Skill1").gameObject
    local s1 = CharSkillItem:New(self.battleScene, s1g)
    table.insert(self.skills, s1)

    local s2g = self.transform:Find("Skill/Skill2").gameObject
    local s2 = CharSkillItem:New(self.battleScene, s2g)
    table.insert(self.skills, s2)

    local msg = self.transform:Find("Skill/MainSkill").gameObject
    local ms = CharSkillItem:New(self.battleScene, msg)

    table.insert(self.skills, ms)

    for k, v in ipairs(self.skills) do
        v.longPressDownDelegate = handler(self.battleScene, self.battleScene.onSkillLongPressDown)
        v.longPressUpDelegate = handler(self.battleScene, self.battleScene.onSkillLongPressUp)
    end
    self.dress_my_dressName = self.transform:Find("Base/dress_my/dressName"):GetComponent("Text")
    self.dress_null_dressName = self.transform:Find("Base/dress_null/dressName"):GetComponent("Text")
    self.dress_dressName = self.transform:Find("Base/dress/dressName"):GetComponent("Text")
    self.move_t = self.transform:Find("Base/Move/tt"):GetComponent("Text")
    self.Atk_t = self.transform:Find("Base/Atk/tt"):GetComponent("Text")
    if isENChannel() then
        if getCurrentLan() == "English" then
            self.dress_my_dressName.fontSize = 21
            self.dress_null_dressName.fontSize = 21
            self.dress_dressName.fontSize = 21
        end
        if getCurrentLan() == "Thai" then
            self.dress_my_dressName.fontSize = 21
            self.dress_null_dressName.fontSize = 21
            self.dress_dressName.fontSize = 21
            self.move_t.fontSize = 20
            self.Atk_t.fontSize = 20
        end
        
    end

    self.gameObject:SetActive(false)

    return self
end

function BattleHeroInfo:refreshScroll()
    self.SCView:NewScroll(
        self.buffitem,
        #self.ShowList_Buff,
        function(Tr_item, _ItemId)
            self:OnRefreshBuff(Tr_item, _ItemId + 1)
        end

       
    )
end
function BattleHeroInfo:ContiRefeshBuff()
    self.SCView:ContinueScroll(#self.ShowList_Buff)

end

function BattleHeroInfo:GetBuffList(u) 

    self.ShowList_Buff = {}
    local buffi = 1

    local buffs = u.buffs
    for k, buff in pairs(buffs) do
        local isshow = buff.cfg.is_show
        if isshow == 1 then
                --self.buffIcons[buffi].gameObject:SetActive(true)
                --local count = buff.count
                --self.buffIcons[buffi]:SetBuff(buff.cfg, count, buff.overlay)
                buffi = buffi + 1
                table.insert(self.ShowList_Buff,buff)
        end
    end
end

function BattleHeroInfo:ChoseBuff(_hi)
    for k,v in ipairs(self.buffIcons) do
        v:MakeSelected(v == _hi)     
    end
end

function BattleHeroInfo:OnRefreshBuff(_transform, ID)
    local qi =
    BuffIcon:SetBuffInfo(
    _transform,
    self.ShowList_Buff[ID],
    self.battleScene,
    handler(self, self.ShowBuffInfo),
    function (_hi)
        self:ChoseBuff(_hi)
    end
)
   table.insert(self.buffIcons, qi)   
end

function BattleHeroInfo:ShowBuffInfo(bJo, turn)
    --[[for i = 1, #self.buffIcons do
        self.buffIcons[i]:MakeSelected(false)
    end
    --]]

    self.go_buff:SetActive(true)

    self.buffName1.text = bJo.name

    if bJo.count_ti == "NextDmgSkill" or bJo.count_ti == "NextSkill" or bJo.count_ti == "AnyNextSkill" or bJo.count_ti == "NextAtk" or bJo.count_ti == "NextTakeDmg" or bJo.count_ti == "NextPA" then
        --10561 增益效果(%d次)
        --10565 减益效果(%d次)
        local strId = 10440
        if bJo.type_tag == 1 then
            strId = 10561
        elseif bJo.type_tag == 2 then
            strId = 10565
        end
        self.buffName2.text =string.format(GetUITransTex(strId), turn)
    else
        --10560 增益效果(%d回合)
        --10564 减益效果(%d回合)
        local strId = 10439
        if bJo.type_tag == 1 then
            strId = 10560
        elseif bJo.type_tag == 2 then
            strId = 10564
        end
        self.buffName2.text = string.format(GetUITransTex(strId), turn)
    end

    self.buff.text = bJo.desc
end

function BattleHeroInfo:ShowInfo(u)


    --返回键注册
    DD:AddBackBtn(function (  )
        self:OnCloseClick()
    end);

    EasyTouch.SetEnabled(false)

    self.gameObject:SetActive(true)
    self.btn_close.enabled = true

    self.go_buff:SetActive(false)

    local heroJo = UnitConfig.instance():getCfgWithId(u.id)

    if u:isMe() and not heroJo.isNpc then
        self.img_job.gameObject:SetActive(true)
        self.tex_job.gameObject:SetActive(true)
        self.img_job.sprite = DD.Atlas:get_Item(tostring(heroJo.job));
        self.img_job:SetNativeSize()
        local job_name = heroJo.job_name or heroJo.job or ""
        self.tex_job.text = job_name .. " -"
    else
        self.img_job.gameObject:SetActive(false)
        self.tex_job.gameObject:SetActive(false)
    end
    self.img_element.sprite = DD.SkillAtlas:get_Item("attr_" .. u.ele);

    self.lv.text = u.lv or "50"
    self.tex_hp.text = u.hp .. "/" .. u.max_hp
    self.img_hp.fillAmount = u.hp / u.max_hp

    local atk = 0
    if u.attr == 1 then
        self.tex_atk.text = GetUITransTex(10008)
    else
        self.tex_atk.text =  GetUITransTex(10547)
    end

    local atkAdd = 0
    local baseAtk = 0
    local realAtk = u:getAtk()
    self.tex_attrs[1].text = realAtk
    if u.attr == 1 then
        baseAtk = u.atk1
        atkAdd = realAtk - baseAtk
    else
        baseAtk = u.atk2
        atkAdd = realAtk - baseAtk
        self.tex_attrs[1].text = realAtk
    end

    if atkAdd > 0 then
        self.tex_attrs[1].color = Color32(0, 255, 150, 255)
        self.tex_arrow[1].gameObject:SetActive(true)
        self.tex_arrow[1].transform.localEulerAngles = Vector3(0, 0, 0)
        self.tex_arrow[1].color = Color32(0, 255, 150, 255)
    elseif atkAdd < 0 then
        self.tex_attrs[1].color = Color32(255, 0, 84, 255)
        self.tex_arrow[1].gameObject:SetActive(true)
        self.tex_arrow[1].transform.localEulerAngles = Vector3(0, 0, 180)
        self.tex_arrow[1].color = Color32(255, 0, 84, 255)
    else
        self.tex_attrs[1].color = Color(1, 1, 1)
        self.tex_arrow[1].gameObject:SetActive(false)
    end

    local baseDef1 = u.def1
    local def1 = u:getDef1()
    local def1Add = def1 - baseDef1
    self.tex_attrs[2].text = u:getDef1()
    if def1Add > 0 then
        self.tex_attrs[2].color = Color32(0, 255, 150, 255)
        self.tex_arrow[2].gameObject:SetActive(true)
        self.tex_arrow[2].transform.localEulerAngles = Vector3(0, 0, 0)
        self.tex_arrow[2].color = Color32(0, 255, 150, 255)
    elseif def1Add < 0 then
        self.tex_attrs[2].color = Color32(255, 0, 84, 255)
        self.tex_arrow[2].gameObject:SetActive(true)
        self.tex_arrow[2].transform.localEulerAngles = Vector3(0, 0, 180)
        self.tex_arrow[2].color = Color32(255, 0, 84, 255)
    else
        self.tex_attrs[2].color = Color(1, 1, 1)
        self.tex_arrow[2].gameObject:SetActive(false)
    end

    local baseDef2 = u.def2
    local def2 = u:getDef2()
    local def2Add = def2 - baseDef2
    self.tex_attrs[3].text = u:getDef2()
    if def2Add > 0 then
        self.tex_attrs[3].color = Color32(0, 255, 150, 255)
        self.tex_arrow[3].gameObject:SetActive(true)
        self.tex_arrow[3].transform.localEulerAngles = Vector3(0, 0, 0)
        self.tex_arrow[3].color = Color32(0, 255, 150, 255)
    elseif def2Add < 0 then
        self.tex_attrs[3].color = Color32(255, 0, 84, 255)
        self.tex_arrow[3].gameObject:SetActive(true)
        self.tex_arrow[3].transform.localEulerAngles = Vector3(0, 0, 180)
        self.tex_arrow[3].color = Color32(255, 0, 84, 255)
    else
        self.tex_attrs[3].color = Color(1, 1, 1)
        self.tex_arrow[3].gameObject:SetActive(false)
    end

    local baseLuck = u.luk
    local luck = u:getLuckNum()
    self.tex_attrs[4].text = luck
    local dif = luck - baseLuck
    if dif > 0 then
        self.tex_attrs[4].color = Color32(0, 255, 150, 255)
        self.tex_arrow[4].gameObject:SetActive(true)
        self.tex_arrow[4].transform.localEulerAngles = Vector3(0, 0, 0)
        self.tex_arrow[4].color = Color32(0, 255, 150, 255)
    elseif dif < 0 then
        self.tex_attrs[4].color = Color32(255, 0, 84, 255)
        self.tex_arrow[4].gameObject:SetActive(true)
        self.tex_arrow[4].transform.localEulerAngles = Vector3(0, 0, 180)
        self.tex_arrow[4].color = Color32(255, 0, 84, 255)
    else
        self.tex_attrs[4].color = Color(1, 1, 1)
        self.tex_arrow[4].gameObject:SetActive(false)
    end

    self.name.text = heroJo.name

    for i, v in ipairs(self.tags) do
        v.transform.parent.gameObject:SetActive(false)
    end

    if not string.IsNullOrEmpty(heroJo.tag1) then
        self.tags[1].transform.parent.gameObject:SetActive(true)
        self.tags[1].text = heroJo.tag1
    end

    if not string.IsNullOrEmpty(heroJo.tag2) then
        self.tags[2].transform.parent.gameObject:SetActive(true)
        self.tags[2].text = heroJo.tag2
    end

    if not string.IsNullOrEmpty(heroJo.tag3) then
        self.tags[3].transform.parent.gameObject:SetActive(true)
        self.tags[3].text = heroJo.tag3
    end

    self.HeroId = 0
    self.SkinId = 0
    self.Sid = 0
    if u.id ~= nil then
        self.HeroId = u.id
    end
    if u.avatarid ~= nil then
        self.Sid = u.avatarid
    end
    if u.skinid ~= nil then
        self.SkinId = u.skinid
    end
    if self.Sid > 0 then
        local skin = ""
        if self.SkinId > 0 then
            skin = "_" .. tostring(self.SkinId)
        end
        local headImg = "min_" .. tostring(self.Sid) .. skin
        if self.battleScene.HeroAtlas and self.battleScene.HeroAtlas:ContainsKey(headImg) then
            self.img_head.sprite = self.battleScene.HeroAtlas:get_Item(headImg)
        end
    --职业图标
        -- self.img_attr.sprite = DD.Atlas:get_Item("b" .. u.job);
    end

    if not u:isPhantom() and not u:IsSummon() then

        --通用纪年
        if u.dressid ~= nil then
            -- local dressId = 0
            local dVar = nil
            if u:isMe() then
                local dID = 0
                local dresses = GBLua.Instance().dress;
                local dVar = nil
                local gbHero = GBIns:getHeroWithHeroId(u.id)

                for k, v in ipairs(dresses) do
                    if self.battleScene:getBattleType() == BattleType.Tower then
                        if v.towerHeroId and v.towerHeroId == u.dbId then
                            dVar = v
                            -- dressId = v.did
                            break
                        end
                    else
                        if v.heroid and v.heroid == u.dbId then
                            dVar = v
                            -- dressId = v.did
                            break
                        end
                    end
                end
            end

            local dressId = u.dressid
            if u.dressid == 0 then
                self.go_lizhuangNull:SetActive(true)
                self.go_lizhuang:SetActive(false)
            else
                self.go_lizhuangNull:SetActive(false)
                self.go_lizhuang:SetActive(true)

                local cDress = DressConfig.instance():getDressById(dressId)
                local dressJo = DressConfig.instance():getDressById(dressId)

                self.lizhuangImg.sprite = LG.AssetMgr.LoadAbSprite(string.format("dress_%d", dressId), ""..dressId, "Dress");

                self.lizhuang_name.text=dressJo.name;
                self.lizhuangText.text="";
                if dressJo.p1 ~= nil and dressJo.p1 > 0 then
                    self.lizhuangText.text = self:GetLizhuangBd(dressJo.p1_type, dressJo.p1, dressJo.p1_cons)
                end
                if dressJo.p2 ~= nil and dressJo.p2 > 0 then
                     self.lizhuangText.text =self.lizhuangText.text.."\n".. self:GetLizhuangBd(dressJo.p2_type, dressJo.p2, dressJo.p2_cons)
                end

                if dVar and dVar.affix > 0 then
                    local aff = DressConfig.instance():getAffixById(dVar.affix)
                    if aff and aff.skill > 0 then
                        self.lizhuangText.text =self.lizhuangText.text.."\n".. self:GetLizhuangBd(1, aff.skill, 0)
                    end
                end
            end
            
        else
            self.go_lizhuangNull:SetActive(true)
            self.go_lizhuang:SetActive(false)
        end

        

        if not heroJo.isNpc then


            --专属纪年
            self.go_lizhuang_my:SetActive(true)
        
            local dressId=heroJo.my_dress_id;
            local cDress = DressConfig.instance():getDressById(dressId)
            local dressJo = DressConfig.instance():getDressById(dressId)

            self.lizhuangImg_my.sprite = LG.AssetMgr.LoadAbSprite(string.format("dress_%d", dressId), ""..dressId, "Dress");

            self.lizhuang_name_my.text=dressJo.name;
            self.lizhuangText_my.text="";
            if dressJo.p1 ~= nil and dressJo.p1 > 0 then
                self.lizhuangText_my.text = self:GetLizhuangBd(dressJo.p1_type, dressJo.p1, dressJo.p1_cons)
            end
            if dressJo.p2 ~= nil and dressJo.p2 > 0 then
                self.lizhuangText_my.text =self.lizhuangText_my.text.."\n".. self:GetLizhuangBd(dressJo.p2_type, dressJo.p2, dressJo.p2_cons)
            end

            if dVar and dVar.affix > 0 then
                local aff = DressConfig.instance():getAffixById(dVar.affix)
                if aff and aff.skill > 0 then
                    self.lizhuangText_my.text =self.lizhuangText_my.text.."\n".. self:GetLizhuangBd(1, aff.skill, 0)
                end
            end

            --是否解锁
            if u.exc_dressid == nil or u.exc_dressid == 0 then
                self.go_lizhuang_my_lock:SetActive(true)
            else
                self.go_lizhuang_my_lock:SetActive(false)
            end

            self.skills[1].transform.parent.gameObject:SetActive(true)
            for i = 1, 3 do
                if u.skills[i] ~= nil then
                    self.skills[i].gameObject:SetActive(true)
                    self.skills[i]:RefeshSkill(i == 3, self.HeroId, self.Sid, self.SkinId, u.skills[i])
                else
                    self.skills[i].gameObject:SetActive(false)
                end
            end
            self.img_move.sprite = DD.Atlas:get_Item("mov_" .. heroJo.move);
            self.img_atk.sprite = DD.Atlas:get_Item("atk_" .. heroJo.job);
    
            self.go_enemyDesc:SetActive(false)
        else
            self.skills[1].transform.parent.gameObject:SetActive(false)
            self.img_move.sprite = DD.Atlas:get_Item("mov_" .. heroJo.move);
            self.img_atk.sprite = DD.Atlas:get_Item("atk_" .. heroJo.rng);

            self.desc.text = heroJo.npc_desc
            self.go_enemyDesc:SetActive(true)

            self.go_lizhuang_my:SetActive(false)
            self.go_lizhuangNull:SetActive(false)
            self.go_lizhuang:SetActive(false)
        end
    else
        self.go_lizhuang_my:SetActive(false)
        self.go_lizhuangNull:SetActive(false)
        self.go_lizhuang:SetActive(false)

        self.skills[1].transform.parent.gameObject:SetActive(false)
        self.img_move.sprite = DD.Atlas:get_Item("mov_" .. heroJo.move);
        self.img_atk.sprite = DD.Atlas:get_Item("atk_" .. heroJo.rng);

        self.go_enemyDesc:SetActive(true)
        self.desc.text = heroJo.npc_desc
    end

   

    self.img_move:SetNativeSize()
    self.img_atk:SetNativeSize()
    self:GetBuffList(u)
    
    self:ContiRefeshBuff()
    --self:RefeshBuffInfo(u)
end

function BattleHeroInfo:GetLizhuangBd(type, skillID, val)
    local bd = ""

    local skillJo = SkillConfig.instance():getConfigWithId(skillID)
    local heroJo = UnitConfig.instance():getCfgWithId(self.HeroId)

    if type == 1 then
        bd = "<color=#ff0>" .. skillJo.name .. "</color>:" .. skillJo.desc;
    elseif type == 2 then
        if self.HeroId == val then
            bd = "<color=#ff0>" .. skillJo.name .. "</color>:" .. skillJo.desc;
        end
    elseif type == 3 then
        if heroJo.job == val then
            bd = "<color=#ff0>" .. skillJo.name .. "</color>:" .. skillJo.desc;
        end
    elseif type == 4 then
        if heroJo.attr == val then
            bd = "<color=#ff0>" .. skillJo.name .. "</color>:" .. skillJo.desc;
        end
    end

    return bd
end

function BattleHeroInfo:RefeshRSkill(ID)
end

function BattleHeroInfo:RefeshBuffInfo(u)
    self.go_buff:SetActive(false)
    for i = 1, #self.buffIcons do
        self.buffIcons[i].gameObject:SetActive(false)
    end

    local buffi = 1

    local buffs = u.buffs
    for k, buff in pairs(buffs) do
        local isshow = buff.cfg.is_show
        if isshow == 1 then
            if buffi <= #self.buffIcons then
                self.buffIcons[buffi].gameObject:SetActive(true)
                local count = buff.count
                self.buffIcons[buffi]:SetBuff(buff.cfg, count, buff.overlay)
                buffi = buffi + 1
            end
        end
    end
end

function BattleHeroInfo:OnCloseClick()
    self:Hide()
end

function BattleHeroInfo:Hide()
    if GBLua.Instance():isRunningBattleTuto() then
        if self.isFirst == nil then
            self.isFirst = true;
            EventDispatcher.instance():dispatchEvent("onBattleHeroBeforeHide")
            return;
        end
    end
    
    EventDispatcher.instance():dispatchEvent("onBattleHeroHide")
    --删除一个返回键
    DD:DelOneBackBtn()
    self.gameObject:SetActive(false)
    local co =coroutine.start(
        function()
            coroutine.step(1)
            EasyTouch.SetEnabled(true)
        end, 
        self.transform
    )
end

return BattleHeroInfo
