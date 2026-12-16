local Hero = {}

Hero.__index = Hero
local NetMgr = require("Utils.NetMgr")
local UnitConfig = import("Config.UnitConfig")
local EventDispatcher = require("Common.EventDispatcher")
local NewTalentConfig = import("Config.NewTalentConfig")
--local json = require "cjson"

function Hero:New(hero_obj, user)
    local self = {}
    setmetatable(self, Hero)
    self.user = user

    self.id = hero_obj.id
    self.hid = hero_obj.hid
    self.lv = hero_obj.lv
    self.exp = hero_obj.exp
    self.star = hero_obj.star
    self.star2 = hero_obj.star2 or 1
    if self.star2 > 6 then
        self.star2 = 6
    end
    self.skill_level = hero_obj.skill_level or 0
    self.skill_level2 = hero_obj.skill_level2 or 0
    self.ult_skills = {}
    if type(hero_obj.ult_skills) == "string" then
        self.ult_skills = json.decode(hero_obj.ult_skills)
    end
    self.ult_level = hero_obj.ult_level or 0
    self.win = hero_obj.win
    self.skin = hero_obj.skin or 0
    self.love_lv = hero_obj.love_lv
    self.love_exp = hero_obj.love_exp
    self.love_slevel = hero_obj.love_slevel
    self.ud_id = hero_obj.ud_id or nil
    self.did1 = hero_obj.ud_id or nil
    for i = 2, 7 do
        self["did" .. i] = hero_obj["ud_id" .. i] or nil
        if self["did" .. i] == 0 then
            self["did" .. i] = nil
        end
    end

    self.skillid1 = hero_obj.skillid1
    self.skillid2 = hero_obj.skillid2
    self.skillid3 = hero_obj.skillid3

    self.cskill1 = hero_obj.cskill1
    self.cskill2 = hero_obj.cskill2
    self.cskill3 = hero_obj.cskill3
    self.bathing = hero_obj.bathing
    self.entrust = hero_obj.entrust --0:无委托，可派遣 1：派遣中

    self.towerHP = hero_obj.tower_hp
    self.towerUP = hero_obj.tower_up or 0
    self.towerUdid = hero_obj.tower_udid or nil
    local unitJo = UnitConfig.instance():getCfgWithId(self.hid)
    if unitJo then
        self.sex_int = unitJo.sex_int
        self.CName = unitJo.name
        self.Rarity = tonumber(unitJo.rarity)
        self.Job = unitJo.job
        self.Element = unitJo.element or 0
    end

    self.building = nil
    self.roomId = nil

    return self
end

function Hero:isInTeam(index)
    if index then
        local team = self.user:GetTeam(index)
        for _i, v in ipairs(team) do
            if v == self.hid then
                return true
            end
        end
    else
        for i = 1, 7 do
            local team = self.user:GetTeam(i)
            for _i, v in ipairs(team) do
                if v == self.hid then
                    return true
                end
            end
        end
    end
    return false
end

function Hero:resetHeroData(_data)
    if _data.lv ~= nil then
        self.lv = tonumber(_data.lv)
    end
    if _data.exp ~= nil then
        self.exp = tonumber(_data.exp)
    end
    if _data.love_lv ~= nil then
        self.love_lv = tonumber(_data.love_lv)
    end
    if _data.love_exp ~= nil then
        self.love_exp = tonumber(_data.love_exp)
    end
end

function Hero:CalcHeroProp(gt)
    return CalcHeroProp(self.hid, self.lv, gt, self.star, nil, self.star2)
end
function Hero:CalcHeroPropLvStar(gt, addlv, addstar, addstar2)
    if addstar2 == nil then
        addstar2 = 0
    end
    return CalcHeroProp(self.hid, self.lv + addlv, gt, self.star + addstar, nil, self.star2 + addstar2)
end

function Hero:equipDress(_ud_id, _type, onsuccess, onfaild)
    if self:updateDress(_ud_id, _type) then
        onsuccess()
    else
        onsuccess()
        return
    end

    NetMgr:RequestAPI(
        "Hero/equipDress",
        {hero_id = self.id, ud_id = _ud_id, eq_type = _type, pre_succ = 1},
        function(resp)
            if resp == nil then
                EventDispatcher.instance():dispatchEvent("ShowErrorBox", 9017)
            else
                --print("Hero/equipDress  resp.Data:  " .. resp.DataAsText)
                local data_txt = Util.Decompress(resp.Data)
                print("data_txt:" .. data_txt)
                local data = json.decode(data_txt)
                self.user:applyCommonMsg(data)

                if data.code == 0 then
                else
                    EventDispatcher.instance():dispatchEvent("ShowErrorBox", data.code)
                end
            end
        end
    )
end

function Hero:updateDress(_ud_id, _type)
    if _type == 10 then
        if self.towerUdid == _ud_id then
            return false
        end
    else
        if self["did" .. _type] == _ud_id then
            return false
        end
    end

    if _type == 10 then
        if self.towerUdid ~= nil and self.towerUdid ~= 0 then
            local dress = self:getDressWithUdid(self.towerUdid)
            dress:UpdateTowerHeroid(nil)
        end

        self.towerUdid = _ud_id
        if self.towerUdid ~= nil and self.towerUdid ~= 0 then
            local dress = self:getDressWithUdid(self.towerUdid)
            dress:UpdateTowerHeroid(self.id)
        end
    else
        local did = self["did" .. _type]
        if did ~= nil and did ~= 0 then
            local dress = self:getDressWithUdid(did)
            if dress then
                dress:UpdateHeroid(nil, _type)
            end
        end

        self["did" .. _type] = _ud_id
        if _ud_id ~= nil and _ud_id ~= 0 then
            local dress = self:getDressWithUdid(_ud_id)
            if dress then
                dress:UpdateHeroid(self.id, _type)
            end
        end
    end

    return true
end

function Hero:inBaseDuty(buildingId, roomId)
    local bid, rid = self:getBaseDuty()
    if buildingId == nil and roomId == nil then
        return rid ~= nil
    end
    return bid == buildingId and rid == roomId
end

function Hero:getBaseDuty()
    return self.building, self.roomId
end

function Hero:setBaseDuty(bid, roomid)
    self.building = bid
    self.roomId = roomid
end

function Hero:getDressWithUdid(_udid)
    return self.user:getDressById(_udid)
end

function Hero:getSkillList()
    local skills = {}
    local heroCfg = UnitConfig.instance():getCfgWithId(self.hid)
    for k, v in pairs(heroCfg.Skills) do
        table.insert(skills, v)
    end
    table.insert(skills, heroCfg.ult)
    local talentCfg = NewTalentConfig.instance():getCfgWithId(self.hid)

    for i = 1, self.skill_level2 do
        local talent = talentCfg.Talent[i]
        if i % 2 ~= 1 then
            local skillid = self["skillid" .. i / 2]
            if skillid ~= 0 and skillid ~= nil then
                local choice = 0
                if talent.skill1 == skillid then
                    choice = 1
                elseif talent.skill2 == skillid then
                    choice = 2
                end

                if choice ~= 0 then
                    if talent["type" .. choice] == 1 then
                        local exskill = talent["exskill" .. choice]
                        local index = table.indexOf(skills, exskill)
                        if index then
                            skills[index] = skillid
                        else
                            table.insert(skills, skillid)
                        end
                    end
                end
            end
        end
    end

    return skills
end

return Hero
