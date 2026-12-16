local testRole = {}

testRole.__index = testRole

local UnitConfig = import("Config.UnitConfig")
local NewTalentConfig = import("Config.NewTalentConfig")
local DressConfig = import("Config.DressConfig")

function testRole:New(tr, onHeroSelectClick, onDressSelectClick, onTalentClick, pos, isP1) 
    local self = {};    
    setmetatable(self, testRole);

    self.transform = tr
    self.gameObject = tr.gameObject

    self.hid = nil
    self.isLeader = pos == 1
    self.skillid1 = 0
    self.skillid2 = 0
    self.skillid3 = 0
    self.ult_skills = {}
    self.skill_level2 = 6
    self.lv = 80
    if isP1 then
        self.defaultX = 0
    else
        self.defaultX = 6
    end
    self.isP1 = isP1
    self.defaultY = pos

    local roleSelect = tr:Find("roleSelect")
    roleSelect:GetComponent("JButton"):SetOnClickLuaCallback(function()
        onHeroSelectClick(self)
    end)
    self.heroImg = roleSelect:GetComponent("Image")

    local dressSelect = tr:Find("commonDress")
    self.dressImg = dressSelect:GetComponent("Image")
    dressSelect:GetComponent("JButton"):SetOnClickLuaCallback(function()
        onDressSelectClick(self)
    end)

    local generateBtn = tr:Find("generateBtn")
    generateBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        self:saveData()
    end)

    local clearBtn = tr:Find("clearBtn")
    clearBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        self:clearData()
    end)

    self.heroLvTxt = self.transform:Find("roleLv"):GetComponent("InputField")
    self.heroStarTxt = self.transform:Find("roleStar"):GetComponent("InputField")
    self.properLvTxt = self.transform:Find("properLv"):GetComponent("InputField")
    self.properStarTxt = self.transform:Find("properStar"):GetComponent("InputField")
    self.dressLvTxt = self.transform:Find("commonDressLv"):GetComponent("InputField")
    self.dressStarTxt = self.transform:Find("commonDressStar"):GetComponent("InputField")
    self.xPos = self.transform:Find("x"):GetComponent("InputField")
    self.yPos = self.transform:Find("y"):GetComponent("InputField")

    local talentBtn = tr:Find("talent")
    talentBtn:GetComponent("JButton"):SetOnClickLuaCallback(function()
        if self.hid ~= nil then
            onTalentClick(self)
        end
    end)

    self.extraPassiveTxt = tr:Find("extraPassive"):GetComponent("InputField")
    self.extraFixSkillTxt = tr:Find("extraFixSkill"):GetComponent("InputField")
    -- self.data = {}
    
    return self;
end

function testRole:setHid(hid)
    self.hid = hid
    if hid then
        local cfg = UnitConfig.instance():getCfgWithId(hid)
        local spID = "s_" .. cfg.sid
        self.heroImg.sprite = DD.HeroAtlas[spID];
        local data = getHeroByHid(hid, self.isP1)
        if data then
            self:refreshByData(data)
        end
    end
end

function testRole:setDress(did)
    self.did = did
    if did then
        local spID = "" .. did .. "_min"
        self.dressImg.sprite = DD.HeroAtlas[spID]
    end
end

function testRole:clearData()
    self.hid = nil
    self.heroImg.sprite = nil
    self.skillid1 = 0
    self.skillid2 = 0
    self.skillid3 = 0
    self.skill_level2 = 0
    self.ult_skills = {}
    self.heroLvTxt.text = ""
    self.heroStarTxt.text = ""
    self.properLvTxt.text = ""
    self.properStarTxt.text = ''
    self.dressLvTxt.text = ""
    self.dressStarTxt.text = ''
    self.extraPassiveTxt.text = ""
    self.extraFixSkillTxt.text = ""
    self.xPos.text = ""
    self.yPos.text = ""

    self.did = nil
    self.dressImg.sprite = nil
end

function testRole:generateData()
    if self.hid ~= nil then
        local data = {}        
        data.hid = self.hid
        data.dressid = self.did
        data.skillid1 = self.skillid1
        data.skillid2 = self.skillid2
        data.skillid3 = self.skillid3
        data.skill_level2 = self.skill_level2
        data.roleLv = tonumber(self.heroLvTxt.text) or 80
        data.roleStar = tonumber(self.heroStarTxt.text) or 6
        data.properLv = tonumber(self.properLvTxt.text) or 80
        data.properStar =  tonumber(self.properStarTxt.text) or 6
        data.dressLv = tonumber(self.dressLvTxt) or 80
        data.dressStar = tonumber(self.dressStarTxt) or 6
        data.extraPassive = self.extraPassiveTxt.text or ""
        data.extraFixSkill = self.extraFixSkillTxt.text or ""
        data.ult_skills = self.ult_skills or {}
        
        saveHero(data, self.isP1)
        --X Y 不跟着英雄走
        data.x = tonumber(self.xPos.text) or self.defaultX
        data.y = tonumber(self.yPos.text) or self.defaultY
        return data
    end
    return nil
end

function testRole:saveData()
    self:generateData()
end

function testRole:initByData(data)
    if data ~= nil and data.hid then
        self:setHid(data.hid)
        self:refreshByData(data)
    end
end

function testRole:refreshByData(data)
    if data ~= nil and data.hid then
        self:setDress(data.dressid)
        self.skillid1 = data.skillid1 or 0
        self.skillid2 = data.skillid2 or 0
        self.skillid3 = data.skillid3 or 0
        self.skill_level2 = data.skill_level2 or 0
        self.ult_skills = data.ult_skills or {}
        self.heroLvTxt.text = data.roleLv or 80
        self.heroStarTxt.text = data.roleStar or 6
        self.properLvTxt.text = data.properLv or 80
        self.properStarTxt.text = data.properStarTxt or 6
        self.dressLvTxt.text = data.dressLv or 80
        self.dressStarTxt.text = data.dressStar or 6
        self.extraPassiveTxt.text = data.extraPassive or ""
        self.extraFixSkillTxt.text = data.extraFixSkill or ""
        self.xPos.text = data.x
        self.yPos.text = data.y
    end
end

function testRole:generateBattleData()
    if self.hid ~= nil then
        local data = {}
        data.id = self.hid
        local cfg = UnitConfig.instance():getCfgWithId(self.hid)
        --配置
        data.cfg_id = cfg.id
        data.x = tonumber(self.xPos.text) or self.defaultX
        data.y = tonumber(self.yPos.text) or self.defaultY
        data.move = cfg.move
        data.attr = cfg.attr
        data.job = cfg.job
        data.avatarid = cfg.sid
        data.ele = cfg.element
        data.attack_range = cfg.rng
        data.isNpc = false
        data.name = cfg.name
        data.ai_order = cfg.ai_order
        data.skinid = 0
        data.leader = self.isLeader
        data.hurt_add = 0
        data.blockBreak = cfg.blockBreak or 0
        data.isBlock = cfg.isBlock or 0
        -- data.obs_hp = cfg
        data.hval = cfg.hval

        -- 纪年  专属纪年
        local exc_dressid = cfg.my_dress_id
        data.exc_dressid = exc_dressid
        data.dressid = self.did

        -- 属性计算
        local heroLv = tonumber(self.heroLvTxt.text) or 80
        local heroStar = tonumber(self.heroStarTxt.text) or 6
        data.lv = heroLv
        data.star = heroStar
        local manaup = cfg.up
        data.atk = CalcHeroProp(self.hid, heroLv, "atk", 6, nil, heroStar)
        data.def1 = CalcHeroProp(self.hid, heroLv, "def1", 6, nil, heroStar)
        data.def2 = CalcHeroProp(self.hid, heroLv, "def2", 6, nil, heroStar)
        data.luk = CalcHeroProp(self.hid, heroLv, "luk", 6, nil, heroStar)
        data.hp = CalcHeroProp(self.hid, heroLv, "hp", 6, nil, heroStar)
        data.manaup = manaup

        local properLv =  tonumber(self.properLvTxt.text) or 80
        local properStar =  tonumber(self.properStarTxt.text) or 6
        data.atk = data.atk + CalcDressProp(exc_dressid, properStar, properLv, "atk", 1)
        data.def1 = data.def1 + CalcDressProp(exc_dressid, properStar, properLv, "def1", 1)
        data.def2 = data.def2 + CalcDressProp(exc_dressid, properStar, properLv, "def2", 1)
        data.hp = data.hp + CalcDressProp(exc_dressid, properStar, properLv, "hp", 1)

        local dressLv = tonumber(self.dressLvTxt) or 80
        local dressStar = tonumber(self.dressStarTxt) or 6
        if self.did then
            data.atk = data.atk + CalcDressProp(self.did, dressStar, dressLv, "atk", 1)
            data.def1 = data.def1 + CalcDressProp(self.did, dressStar, dressLv, "def1", 1)
            data.def2 = data.def2 + CalcDressProp(self.did, dressStar, dressLv, "def2", 1)
            data.hp = data.hp + CalcDressProp(self.did, dressStar, dressLv, "hp", 1)
        end

        --技能，被动
        data.skills = {}
        data.passive = {}
        data.fix_skills = {}
        for k, v in pairs(cfg.Skills) do
            table.insert(data.skills, v)
        end

        table.insert(data.skills, cfg.ult)

        local excDressCfg = DressConfig.instance():getDressById(exc_dressid)
        if excDressCfg then
            table.insert(data.passive, excDressCfg.p1)
        end

        local commonDressCfg = DressConfig.instance():getDressById(self.did) 
        if commonDressCfg then
            table.insert(data.passive, commonDressCfg.p1)
        end

        local talentCfg = NewTalentConfig.instance():getCfgWithId(self.hid)
        for k, v in pairs(talentCfg.staticSkill) do
            if v.unlock_id <= self.skill_level2 then
                table.insert(data.passive, v.skill1)
            end
        end

        for i = 1, self.skill_level2 do
            local talent = talentCfg.Talent[i]
            if i%2 == 1 then
                if talent.type1 == 3 then
                    table.insert(data.passive, talent.skill1)
                end
            else
                local skillid =  self["skillid" .. i/2]
                if skillid ~= 0 then
                    local choice = 0
                    if talent.skill1 == skillid then
                        choice = 1
                    elseif talent.skill2 == skillid then
                        choice = 2
                    end

                    if choice ~= 0 then
                        if talent["type" .. choice] == 1 then
                            local exskill = talent["exskill" .. choice]
                            local index = table.indexOf(data.skills, exskill)
                            if index then
                                data.skills[index] = skillid
                            else
                                table.insert(data.skills, skillid)
                            end
                        else
                            table.insert(data.passive, skillid)
                        end
                    end
                end
            end
        end

        for k, v in pairs(self.ult_skills) do
            local talent = talentCfg.Talent[v]
            table.insert(data.passive, talent.skill1)
        end

        local str1 = self.extraPassiveTxt.text or ""
        for itemstr in string.gmatch(str1, "%d+") do
            table.insert(data.passive, tonumber(itemstr))
        end

        local str2 = self.extraFixSkillTxt.text or ""
        for itemstr in string.gmatch(str2, "%d+") do
            table.insert(data.fix_skills, tonumber(itemstr))
        end

        return data
    end

    return nil
end

return testRole