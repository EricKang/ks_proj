local Stone = {}


Stone.__index = Stone

local ParameterDic = import("Config.Parameter")

function Stone:New(data) 
    local self = {};    
    setmetatable(self, Stone);

    self.id = data.id
    self.uid = data.uid
    self.mid = data.mid
    self.job = data.job
    self.lv = data.lv
    self.add = data.add_ex
    self.count = data.count --未装备的铭文数量（装备时-1，卸载时+1，分解时归0）
    self.locked = data.locked --0:未锁定，1：已锁定
    if data.equip_slot then
        self.slot = json.decode(data.equip_slot) --类型：数组 element define:0:未装备， 装备中：slot_job * 100 + slot_index([1,13])
    else
        self.slot = {}
    end

    return self;
end

--[[
    attrs:  1-hp,2-atk,3-def1,4-def2,5-luck,6-crtdmg
]]
function Stone:getAttrs()
    local attrs = {0, 0, 0, 0, 0, 0}
    local pjo = ParameterDic.instance():getItemCfgWithId(self.mid)
    local pjolv = pjo.ParameterAttr[self.lv]
    attrs[1] = tonumber(pjolv.hp) or 0
    attrs[2] = tonumber(pjolv.atk) or 0
    attrs[3] = tonumber(pjolv.def1) or 0
    attrs[4] = tonumber(pjolv.def2) or 0
    attrs[5] = tonumber(pjolv.luck) or 0
    attrs[6] = tonumber(pjolv.crtdmg) or 0
    if self.add == 1 then
        attrs[5] = attrs[5] + pjolv.ex_luck
    elseif self.add == 2  then
        attrs[5] = attrs[5] + pjolv.ex_luck
        attrs[6] = attrs[6] + pjolv.ex_crtdmg
    end
    return attrs
end

return Stone