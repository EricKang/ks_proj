local StageCondConfig = {}

StageCondConfig.__index = StageCondConfig
local StageConddata = import(".data.StageCond")
local LuaTextTransConfig = import(".LuaTextTransConfig");


function StageCondConfig.instance()
    if StageCondConfig.__instance == nil then
        StageCondConfig.__instance = StageCondConfig:New()
    end

    return StageCondConfig.__instance
end

function StageCondConfig:New()
    local self = {}
    setmetatable(self, StageCondConfig)

    self.cfgs = {}
    for i, v in ipairs(StageConddata) do


        								--翻译
                                        v.desc=LuaTextTransConfig.instance():getStr(v.desc);

        self.cfgs["sc_" .. v.id] = v
    end
    return self
end


function StageCondConfig:getCfgWithID(_id)

    if _id== nil then
        return nil;
    end

    return self.cfgs["sc_" .. _id];
end


return StageCondConfig