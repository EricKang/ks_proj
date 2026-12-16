local Parameter = {
}


Parameter.__index = Parameter;

local itemdata = import(".data.Parameter");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function Parameter.instance()
	-- body
	if Parameter.__instance == nil then
		Parameter.__instance = Parameter:New();
	end

	return Parameter.__instance;
end

function Parameter:New()
	local self = {}; 
    setmetatable(self, Parameter); 

    self.cfgs = {}
	for k,v in pairs(itemdata) do
		
		--翻译
		v.name=LuaTextTransConfig.instance():getStr(v.name);

		self.cfgs["parameter_"..v.id] = v;

		v.Jobs = {};
		if string.find(v.class , "|") == nil then
			table.insert( v.Jobs, tonumber(v.class) )
		else
			local src_arr = string.split( v.class , '|' )
			for k2,v2 in pairs(src_arr) do
				table.insert( v.Jobs, tonumber(v2) )
			end
		end

		for k3,v3 in pairs(self.cfgs["parameter_"..v.id].ParameterAttr) do
			v3.Costs = {};
			if v3.lvup_cost ~= nil then
				v3.lvup_cost = string.gsub(v3.lvup_cost,'{','')
				v3.lvup_cost = string.gsub(v3.lvup_cost,'}','')
				if string.find(v3.lvup_cost , "|") == nil then
					table.insert( v3.Costs, tonumber(v3.lvup_cost) )
				else
					local src_arr = string.split( v3.lvup_cost , '|' )
					for k2,v2 in pairs(src_arr) do
						table.insert( v3.Costs, tonumber(v2) )
					end
				end
			end
	
			v3.Resolves = {};
			if v3.resolve ~= nil then
				v3.resolve = string.gsub(v3.resolve,'{','')
				v3.resolve = string.gsub(v3.resolve,'}','')
				if string.find(v3.resolve , "|") == nil then
					table.insert( v3.Resolves, tonumber(v3.resolve) )
				else
					local src_arr = string.split( v3.resolve , '|' )
					for k2,v2 in pairs(src_arr) do
						table.insert( v3.Resolves, tonumber(v2) )
					end
				end
			end

			v3.Attrs = {};
			for i=1,6 do
				table.insert(v3.Attrs, 0 )
			end

			if v3.hp ~= nil or v3.hp ~= "" then
				v3.Attrs[1] = v3.hp
			end
			if v3.atk ~= nil or v3.atk ~= "" then
				v3.Attrs[2] = v3.atk
			end
			if v3.def1 ~= nil or v3.def1 ~= "" then
				v3.Attrs[3] = v3.def1
			end
			if v3.def2 ~= nil or v3.def2 ~= "" then
				v3.Attrs[4] = v3.def2
			end
			if v3.luck ~= nil or v3.luck ~= "" then
				v3.Attrs[5] = v3.luck
			end
			if v3.crtdmg ~= nil or v3.crtdmg ~= "" then
				v3.Attrs[6] = v3.crtdmg
			end
			if v3.ex_luck ~= nil or v3.ex_luck ~= "" then
				if v3.Attrs[5] ~= nil then
					v3.Attrs[5] = tonumber(v3.ex_luck) + tonumber(v3.Attrs[5])
				else
					v3.Attrs[5] = tonumber(v3.ex_luck)
				end
			end
			if v3.ex_crtdmg ~= nil or v3.ex_crtdmg ~= "" then
				if v3.Attrs[6] ~= nil then
					v3.Attrs[6] = tonumber(v3.ex_crtdmg) + tonumber(v3.Attrs[6])
				else
					v3.Attrs[6] = tonumber(v3.ex_crtdmg)
				end
			end
		end
	end
	
    return self
end

function Parameter:getItemCfgWithId(id)
	return self.cfgs["parameter_"..id];
end

return Parameter;