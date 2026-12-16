local NewTalentConfig = {}



NewTalentConfig.__index = NewTalentConfig;

local skilldata = import(".data.NewTalent");

function NewTalentConfig.instance()
	-- body
	if NewTalentConfig.__instance == nil then
		NewTalentConfig.__instance = NewTalentConfig:New();
	end

	return NewTalentConfig.__instance;
end

function NewTalentConfig:New()
	local self = {}; 
    setmetatable(self, NewTalentConfig); 

    self.cfgs = {}
    for k,v in pairs(skilldata) do
		self.cfgs["skill_"..v.id] = v;

		v.selectSkill={}--可以选择的技能
		v.choiceSkill={}--选项
		v.finalSkil={}--大招
		v.staticSkill={}--固定技能


		for i2,v2 in ipairs(v.Talent) do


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

			--可以选择的技能
			if v2.type1==1 or v2.type1==2 then
				table.insert( v.selectSkill, v2 )
				table.insert( v.choiceSkill, v2.skill1 )
				table.insert( v.choiceSkill, v2.skill2 )
			end
			--自动解锁的被动技能
			if v2.type1==3 then
				table.insert( v.staticSkill, v2 )
			end
			--大招
			if v2.type1==4 or v2.type1==5 then
				table.insert( v.finalSkil, v2 )
			end

		end
	end
	
    return self
end



function NewTalentConfig:getCfgWithId(id)
	local bdfg = self.cfgs["skill_"..id]; 
	return bdfg
end

return NewTalentConfig;