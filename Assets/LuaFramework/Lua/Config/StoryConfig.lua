local StoryConfig = {}

StoryConfig.__index = StoryConfig
local storydata = import(".data.Story")

function StoryConfig.instance()
	-- body
	if StoryConfig.__instance == nil then
		StoryConfig.__instance = StoryConfig:New();
	end

	return StoryConfig.__instance;
end

function StoryConfig:New() 
    local self = {};    
    setmetatable(self, StoryConfig);

    self.cfgs = {}
    self.cfgs_trigger = {}
    for k, v in pairs(storydata) do
        self.cfgs["story_"..v.id] = clone(v)
        if v.trigger ~= nil then
            if string.find( v.trigger, "&") then
                local prefix = string.match( v.trigger, "[%a_]+")
                local sidArr = {}
                for sid in string.gmatch(v.trigger, "%d+") do
                    self.cfgs_trigger[prefix .. sid] = clone(v)
                end
            else
                self.cfgs_trigger[v.trigger] = clone(v)
            end
        end
    end
    return self;
end

function StoryConfig:getCfg()
    return self.cfgs
end

function StoryConfig:getCfgWithId(id)
    return self.cfgs["story_"..id]
end

function StoryConfig:getCfgWithTrigger(trigger)
    return self.cfgs_trigger[trigger]
end

return StoryConfig