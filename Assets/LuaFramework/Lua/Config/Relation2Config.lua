local Relation2Config = {}

local data = import(".data.Relation2");
local RelationItem = import(".RelationItem")
local LuaTextTransConfig = import(".LuaTextTransConfig");

Relation2Config.__index = Relation2Config

function Relation2Config.instance()
	-- body
	if Relation2Config.__instance == nil then
        Relation2Config.__instance = Relation2Config:New();
	end

	return Relation2Config.__instance;
end

function Relation2Config:New() 
    local self = {};    
    setmetatable(self, Relation2Config);

    self.cfgs = {}
    for i, v in ipairs(data) do

		if v.status_switch == 1 or v.status_switch == nil then
            v.name=LuaTextTransConfig.instance():getStr(v.name);
            v.desc=LuaTextTransConfig.instance():getStr(v.desc);

            
            self.cfgs["shili"..v.id] = v
            v.RelationItems = {}
            for _i,_v in ipairs(v.RelationRew) do
                local item = RelationItem:New(_v)
                table.insert(v.RelationItems, item);
            end
            v.RelationRew = nil;
        end

    end
    return self;
end

function Relation2Config:getCfgById(_id)
    if _id == nil then
        return nil
    end

    return self.cfgs["shili".._id]
end

function Relation2Config:getConfigs()
    return self.cfgs
end

return Relation2Config