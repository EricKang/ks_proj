--纪念配置
local DressConfig = {}

local dressdata = import ".data.Dress"
local dressAffixCost = import ".data.DressAffixesCost"
local LuaTextTransConfig = import(".LuaTextTransConfig");
DressConfig.__index = DressConfig

function DressConfig.instance()
	-- body
	if DressConfig.__instance == nil then
		DressConfig.__instance = DressConfig:New();
	end

	return DressConfig.__instance;
end

function DressConfig:New()
    local self = {}
    setmetatable(self, DressConfig)

    local dress = dressdata.Dress
    local lvUPPrice = dressdata.LvUPPrice
    local affix = dressdata.Affix
    local exp = dressdata.Exp
    local attrPrice = dressdata.AttrPrice
    local attr = dressdata.Attr

    self.dressCfgs = {}
    self.properDress = {}
    -- self.dressPassive = {}
    for i, v in ipairs(dress) do

        		        		        								--翻译
                                                                        v.name=LuaTextTransConfig.instance():getStr(v.name);
                                                                        v.desc=LuaTextTransConfig.instance():getStr(v.desc);

        self.dressCfgs["dress_" .. v.id] = v
        
        self.dressCfgs["dress_"..v.id].Resolve = nil;
		if v.resolve ~= "" then
			v.resolve = string.gsub(v.resolve,'{','')
            v.resolve = string.gsub(v.resolve,'}','')
            local Item = JSToItem(v.resolve)
            self.dressCfgs["dress_"..v.id].Resolve = Item
        end
        
        self.dressCfgs["dress_"..v.id].ExResolve = nil;
		if v.ex_resolve ~= "" then
			v.ex_resolve = string.gsub(v.ex_resolve,'{','')
            v.ex_resolve = string.gsub(v.ex_resolve,'}','')
            local Item = JSToItem(v.ex_resolve)
            self.dressCfgs["dress_"..v.id].ExResolve = Item
        end
        --专属纪年
        if v.p1_type == 2 then
            self.properDress["properTo"..v.p1_cons] = v
        end
    end

    self.affixCfg = {}
    for k, v in ipairs(affix) do
        self.affixCfg["affix_".. v.id] = v
    end

    self.affixCostCfg = {}
    for k, v in ipairs(dressAffixCost) do
        self.affixCostCfg["affixCost_"..v.id] = v
    end

    self.lvUpCostCfg = {}
    for k, v in ipairs(lvUPPrice) do
        self.lvUpCostCfg["lvupcost_"..v.id] = v
    end

    self.attrRankCfg = {}
    for k, v in ipairs(attr) do
        self.attrRankCfg["attrRank_"..v.id] = v;
    end

    self.attrPrice = {}
    for k,v in ipairs(attrPrice) do
        self.attrPrice['attrprice_'..v.id] = v
    end

    return self
end

function DressConfig:getDressById(_id)
    if _id == nil then
        return nil
    end
    local dress = self.dressCfgs["dress_" .. _id]
    if dress == nil then
        print("dress is nil " .. _id)
    end
    return dress
end

function DressConfig:getProperDressByHeroid(hid)
    if hid == nil then
        return nil
    end
    return self.properDress["properTo"..hid]
end

function DressConfig:getCfgs(_id)
    return self.dressCfgs
end

function DressConfig:getAffixById(_id)
    return self.affixCfg["affix_" .. _id]
end

function DressConfig:getAffixCostByRarity(rarity)
    if rarity == nil then
        return nil
    end
    return self.affixCostCfg["affixCost_"..rarity];
end

function DressConfig:getAttrRankById(id)
    if id == nil then
        return nil
    end
    return self.attrRankCfg["attrRank_"..id];
end

function DressConfig:getLvUpCount()
    return #self.lvUpCostCfg;
end

function DressConfig:getLvUpPriceByLv(lv)
    if lv == nil then
        return nil;
    end
    local cfg = self.lvUpCostCfg["lvupcost_"..lv]
    if cfg ~= nil then
        return cfg.price
    end
    return 0;
end

function DressConfig:getDressByPassive(p)
    return self.dressPassive["passive_" .. p]
end

function DressConfig:getAttrPriceByLockNum(lock)
    return self.attrPrice['attrprice_'..lock]
end

return DressConfig
