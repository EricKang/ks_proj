local SkillLvConfigEx = {}



SkillLvConfigEx.__index = SkillLvConfigEx;

local skilldata = import(".data.ExSkillLvUp");

function SkillLvConfigEx.instance()
	-- body
	if SkillLvConfigEx.__instance == nil then
		SkillLvConfigEx.__instance = SkillLvConfigEx:New();
	end

	return SkillLvConfigEx.__instance;
end

function SkillLvConfigEx:New()
	local self = {}; 
    setmetatable(self, SkillLvConfigEx); 

    self.cfgs = {}
    for k,v in pairs(skilldata) do
		self.cfgs["skill_"..v.id] = v;

		for i2,v2 in ipairs(v.unlock) do
			v2["UnlockItems"] = {}
			if v2.unlock_item ~= "" then
				if string.find(v2.unlock_item , "}{") == nil then
					v2.unlock_item = string.gsub(v2.unlock_item,'{','')
					v2.unlock_item = string.gsub(v2.unlock_item,'}','')
					local itemStr = string.split( v2.unlock_item , '#' )
					local Item = JSToItem(itemStr[1])
					table.insert( v2.UnlockItems, Item)
				else
					local src_arr = string.split( v2.unlock_item , '}{' )
					for k3,v3 in pairs(src_arr) do
						local itemStr = string.gsub(v3,'{','')
						itemStr = string.gsub(itemStr,'}','')
						--logError(itemStr)
						local Item = JSToItem(itemStr)
						table.insert( v2.UnlockItems, Item)
					end
				end	
			end
		end
    end
    return self
end



function SkillLvConfigEx:getCfgWithId(id)
	return self.cfgs["skill_"..id];
end

return SkillLvConfigEx;