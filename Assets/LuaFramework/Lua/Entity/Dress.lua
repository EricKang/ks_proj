local Dress = {}

Dress.__index = Dress

local DressConfig = import("Config.DressConfig")

function Dress:New(ddata)
    local self = {}
    setmetatable(self, Dress)
    --{"id":3400193,"did":20011,"hp":0,"atk":0,"def1":0,"def2":0,"lv":1,"star":1,"h_rank":2,"a_rank":2,"d_rank":1,"d2_rank":3,"affix":19,"uid":12900193}

    self.id = ddata.id
    self.did = ddata.did --配置ID
    self.lv = ddata.lv --等级
    self.star = ddata.star --星级
    self.h_rank = ddata.h_rank --hp品级
    self.a_rank = ddata.a_rank --攻击品级
    self.d_rank = ddata.d_rank --防御品级
    self.d2_rank = ddata.d2_rank --抗性品级
    self.heroid1 = ddata.heroid --装备的属性
    for i = 2, 7 do
        self["heroid" .. i] = ddata["heroid" .. i]
    end

    self.towerHeroId = ddata.tower_hid
    self.affix = ddata.affix --词缀
    self.isLock = ddata.is_locked or 0--纪年锁 

    local dressJo = DressConfig:instance():getDressById(self.did)
    if dressJo then
        self.CName = dressJo.name

        self.Rarity = dressJo.rarity
    else
        print("dress doesn't exist" .. self.did)
    end
    --print('-------------------------GetPropHp:'..self:GetProp('hp'));
    return self
end

--获得属性
function Dress:GetProp(gt, ignoreStarLimit)
    -- body
    local rank = 1
    
    if gt == "hp" then
        rank = self.h_rank
    elseif gt == "atk" then
        rank = self.a_rank
    elseif gt == "def1" then
        rank = self.d_rank
    elseif gt == "def2" then
        rank = self.d2_rank
    end

    if self.star < DressAttrUnlock and ignoreStarLimit ~= true then
        rank = 1
    end
    
    return CalcDressProp(self.did, self.star, self.lv, gt, rank)
end

function Dress:GetPropForceRank(gt, rank)
    return CalcDressProp(self.did, self.star, self.lv, gt, rank)
end

--获得下一个星级的属性
function Dress:GetNextStarProp(gt)
    local nextStar = self.star + 1
    local rank = 1
    if gt == "hp" then
        rank = self.h_rank
    elseif gt == "atk" then
        rank = self.a_rank
    elseif gt == "def1" then
        rank = self.d_rank
    elseif gt == "def2" then
        rank = self.d2_rank
    end

    if nextStar < 3 then
        rank = 1
    end

    return CalcDressProp(self.did, nextStar, self.lv, gt, rank)
end
--获得下一个等级的属性
function Dress:GetNextLvProp(gt, addnum)
    if addnum == nil then
        addnum = 1
    end
    local nextLv = self.lv + addnum

    local rank = 1
    if gt == "hp" then
        rank = self.h_rank
    elseif gt == "atk" then
        rank = self.a_rank
    elseif gt == "def1" then
        rank = self.d_rank
    elseif gt == "def2" then
        rank = self.d2_rank
    end

    if self.star < DressAttrUnlock then
        rank = 1
    end

    return CalcDressProp(self.did, self.star, nextLv, gt, rank)
end

function Dress:getAttrFac(gt)
    if gt == "hp" then
        return DressConfig.instance():getAttrRankById(self.h_rank).p
    elseif gt == "atk" then
        return DressConfig.instance():getAttrRankById(self.a_rank).p
    elseif gt == "def1" then
        return DressConfig.instance():getAttrRankById(self.d_rank).p
    elseif gt == "def2" then
        return DressConfig.instance():getAttrRankById(self.d2_rank).p
    else
        return 0
    end
end

function Dress:UpdateHeroid(_heroid, teamIndex)
    local teams = {}
    --编队id不为空，当前编队本纪年所对应的角色删除纪年
    if teamIndex ~= nil then
        table.insert(teams, teamIndex)
    else
        --编队纪年为空，删除纪年操作
        if _heroid == nil then
            teams = {1, 2, 3, 4, 5, 7}
        end
    end

    if #teams == 0 then
        return
    end

    for k, v in pairs(teams) do
        local lastHeroid = self["heroid" .. v]
        if lastHeroid ~= nil and lastHeroid ~= 0 and lastHeroid ~= _heroid then
            local hero = GBIns:getHeroWithId(lastHeroid)
            hero["did" .. v] = nil
        end
        self["heroid" .. v] = _heroid
    end
end

function Dress:UpdateTowerHeroid(_hid)
    local lastHeroid = self.towerHeroId
    if lastHeroid ~= nil and lastHeroid ~= 0 and lastHeroid ~= _hid then
        local hero = GBIns:getHeroWithId(lastHeroid)
        hero.towerUdid = nil
    end
    self.towerHeroId = _hid
end

function Dress:isInTeam(index)
    if index then
        if index == 10 then
            return self.towerHeroId ~= nil
        else
            return self["heroid" .. index] ~= nil
        end
    else
        if self.towerHeroId ~= nil then
            return true
        else
            for i = 1,7 do
                if self["heroid" .. i] ~= nil then
                    return true
                end
            end
        end
    end
    return false
end

return Dress
