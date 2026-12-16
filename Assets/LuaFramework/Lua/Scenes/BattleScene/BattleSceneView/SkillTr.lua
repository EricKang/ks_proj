local SkillTr = {}

SkillTr.__index = SkillTr

local CardBuff = import ".CardBuff"
local BuffConfig = import("Config.BuffConfig")
local TileObjConfig = import "Config.TileObjConfig"
local CardBuff = import ".CardBuff"
local SkillRangeView = import ".SkillRangeView"
local SkillConfig = import "Config.SkillConfig"
local UnitConfig = import "Config.UnitConfig"
local GBLua = import("Entity.GBLua");

function SkillTr:New(transform, bs) 
    local self = {};    
    setmetatable(self, SkillTr);

    self.battleScene = bs
    self.gameObject = transform.gameObject
    self.transform = transform

    self.go_buffs = transform:Find("buffs").gameObject

    self.skillRange = SkillRangeView:New(transform:Find("SkillRange"))
    self.skillRange2 = SkillRangeView:New(transform:Find("SkillRange2"))

    -- local closeBtn = transform:Find("close"):GetComponent("JButton")
    -- closeBtn:SetOnClickLuaCallback(handler(self, self.hideSelf))

    self.head = transform:Find("head/img"):GetComponent("Image")
    self.icon = transform:Find("head/icon"):GetComponent("Image")
    self.cost = transform:Find("cost"):GetComponent("Text")
    self.hname = transform:Find("name"):GetComponent("Text")
    self.title = transform:Find("title"):GetComponent("Text")
    self.info = transform:Find("info"):GetComponent("Text")
    self.element = transform:Find("element/icon"):GetComponent("Image")

    self.go_u1 = transform:Find("point").gameObject
    self.go_u2 = transform:Find("infoNameBg").gameObject
    self.go_u3 = transform:Find("infoName").gameObject
 
  

    self.cBuffs = {}

    local cb = nil
    local temp_tr = nil
    for i = 1, 5 do
        temp_tr = transform:Find("buffs/Cardbuff" .. i)
        if temp_tr then
            cb = CardBuff:New(temp_tr)
            table.insert(self.cBuffs, cb)
        end
    end

    self.go_buffs:SetActive(false)

    return self;
end

function SkillTr:Show(b, pms)
    self.gameObject:SetActive(b)
    if b then 
        local heroName = pms.heroName or "英雄名"
        local isFinal = pms.isFinal or false
        local isCom = pms.isCom or false
        local skillid = pms.skillid
        local skillcfg = nil
        local cost = nil
        local title = nil
        local content = nil
        local skillElement = nil
        local isUse = pms.isUse or false
        --有skillid ->ShowCard; 无-> UseCard
        if skillid then
            skillcfg = SkillConfig.instance():getConfigWithId(skillid)
            cost = skillcfg.cost
            title = skillcfg.name
            local val1 = skillcfg.val1 or ""
            local ex_dmg = skillcfg.ex_dmg or ""
            local str = skillcfg.desc
            local desc1 = string.gsub(str, "{val1}", val1)
            content = string.gsub(desc1, "{ex_dmg}", ex_dmg)
        else
            cost = pms.cost or 0
            title = pms.title or "技能名"
            content = pms.content or "技能描述"
        end
        local sid = pms.sid
        local heroid = pms.heroid

        self.go_u1:SetActive(true)
        self.go_u2:SetActive(true)
        self.go_u3:SetActive(true)

        self.icon.gameObject:SetActive(isCom)
        self.head.gameObject:SetActive(not isCom)

        --有 skillcfg ->ShowCard; 无-> UseCard
        if not isUse then
            if not isFinal then
                local ic = skillcfg.icon
                local atlas = DD.SkillAtlas or (self.battleScene and self.battleScene.SkillAtlas)
                -- if self.battleScene.SkillAtlas and self.battleScene.SkillAtlas:ContainsKey(ic) then
                if atlas then
                    self.icon.sprite = atlas:get_Item(ic); 
                end
                
            end

            self.skillRange.gameObject:SetActive(skillcfg.skill_rng ~= nil)
            self.skillRange2.gameObject:SetActive(skillcfg.skill_rng ~= nil)

            if skillcfg.skill_rng then
                self.skillRange:Set(skillcfg.skill_rng)
                self.skillRange2:Set2(skillcfg.skill_rng)
            end
        
            for i, v in pairs(self.cBuffs) do
                v.gameObject:SetActive(false)
            end
        
            local index = 1
            
            if skillcfg.show_buff ~= nil then
                local showBuffs = string.split(skillcfg.show_buff,"|")
                for i,v in ipairs(showBuffs) do
                    local buff = BuffConfig.instance():getCfgWithId(v)
                    if buff and buff.is_show and buff.is_show > 0 then
                        self.cBuffs[index]:SetBuff(buff)
                        index = index + 1
                    end

                    local tileObj = TileObjConfig.instance():getCfgWithId(v)
                    if tileObj and tileObj.is_show and tileObj.is_show > 0 then
                        self.cBuffs[index]:SetTileObj(tileObj)
                        index = index + 1
                    end
                end
            end

            local skin = ""
            if heroid then
                if not isCom then
                    local hero = GBLua.Instance():getHeroWithHeroId(heroid)
                    if hero and hero.skin > 0 then
                        skin = "_" .. hero.skin
                    end
                end
            
            
                local headImg = string.format("h%d", sid) .. skin
                local atlas = DD.HeroAtlas or (self.battleScene and self.battleScene.HeroAtlas)
                -- if self.battleScene.HeroAtlas and self.battleScene.HeroAtlas:ContainsKey(headImg) then
                if atlas then
                    self.head.sprite = atlas:get_Item(headImg)
                end
            end
            self.go_buffs:SetActive(true)
        else
            if isCom then
                self.icon.sprite = pms.icon
            else
                if pms.sid > 0 then
                    local skin = ""
                    if pms.skinid > 0 then
                        skin = "_" .. tostring(pms.skinid)
                    end
                    local headImg = "h" .. tostring(pms.sid) .. skin
                    local atlas = DD.HeroAtlas or (self.battleScene and self.battleScene.HeroAtlas)
                    if atlas then
                        self.head.sprite = atlas:get_Item(headImg)
                    end
                end
            end
            self.go_buffs:SetActive(false)
        end

        

        self.hname.text = heroName

        self.cost.text = cost
        --self.info.text = content

        if isENChannel() then
            if getCurrentLan() == "Thai" then
                no_breaking_space=""
                self.info.text =string.gsub(content,"%s", no_breaking_space,10)
            else
                self.info.text = content
            end
        else
            self.info.text = content
        end


        skillcfg = SkillConfig.instance():getConfigWithId(skillid)
        if skillcfg then
            self.element.sprite = DD.SkillAtlas["attr_"..skillcfg.element];
        end

        if isCom then
            self.hname.text =GetUITransTex(10272)
        end
    
        self.title.text = title
    end
end

return SkillTr