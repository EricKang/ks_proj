local NpcConfig = {}
NpcConfig.__index = NpcConfig;

local npc = require("Config.data.Npc");
local pannel_data = require("Config.data.Panel");
local GameConfig = require "Config.data.GameConfig"
--local LuaTextTransConfig = import(".LuaTextTransConfig");
--local 

function NpcConfig.instance()
	-- body
	if NpcConfig.__instance == nil then
        NpcConfig.__instance = NpcConfig:New();
	end

	return NpcConfig.__instance;
end



function NpcConfig:New()
	local self = {}; 
    setmetatable(self, NpcConfig); 

    self.cfgs = {}
    --[[for k,v in pairs(npc) do
    	self.cfgs["npc_"..v.id] = v;
    end]]
    
    return self
end

function NpcConfig:getHeroDataWithId( _id , lv , stage_attr , from_unit , attr_rate )
    -- body
    
    local attr_rate_hp = 100
    local attr_rate_atk = 100
    local attr_rate_def1 = 100
    local attr_rate_def2 = 100
    local attr_rate_luk = 100

    if attr_rate ~= nil and attr_rate ~= "" then
        
        local attr_arr = string.split( attr_rate , '|' )

        attr_rate_hp = attr_rate_hp + tonumber(attr_arr[1]);
        attr_rate_atk = attr_rate_atk + tonumber(attr_arr[2]);
        attr_rate_def1 = attr_rate_def1 + tonumber(attr_arr[3]);
        attr_rate_def2 = attr_rate_def2 + tonumber(attr_arr[4]);
        attr_rate_luk = attr_rate_luk + tonumber(attr_arr[5]);
        

    end

    local basedata = self:getNpcBaseDataWithId(_id , from_unit )
    local cfg = {}
    --skills job passive attr avatarid attack_range manaup
    lv = lv or 1;
    stage_attr = stage_attr or 0;

    --面板属性*(角色升级系数 + 关卡属性系数)*角色属性系数
    local pdata = pannel_data[lv]; --面板属性

    local _num = ((GameConfig.role_factor + stage_attr)/10000.0 ) ;
    

                --翻译
                --[[basedata.name=LuaTextTransConfig.instance():getStr(basedata.name);
                basedata.npc_desc=LuaTextTransConfig.instance():getStr(basedata.npc_desc);
                basedata.npc_info=LuaTextTransConfig.instance():getStr(basedata.npc_info);]]

    cfg.job = basedata.job;
    cfg.attr = basedata.attr;
    cfg.isStand = basedata.no_standspot;
    cfg.atk = math.ceil( pdata.atk*(_num *basedata.atk)*attr_rate_atk/100.0 );
    cfg.def1 = math.ceil(pdata.def1 *(_num *basedata.def1)*attr_rate_def1/100.0 );--basedata.def1;
    cfg.def2 = math.ceil(pdata.def2 *(_num *basedata.def2)*attr_rate_def2/100.0 );--basedata.def2;
    cfg.luk = math.ceil(pdata.luk*(_num *basedata.luk)*attr_rate_luk/100.0 ); --basedata.luk;
    cfg.move = basedata.move;
    cfg.hp = math.ceil(pdata.hp*(_num *basedata.hp)*attr_rate_hp/100.0 ); --basedata.hp;
    cfg.avatarid = basedata.sid;
    cfg.attack_range = basedata.rng;
    cfg.ele = tonumber(basedata.element)
    cfg.hval = basedata.hval
    cfg.obs_hp = basedata.obs_hp
    if from_unit == true then
        cfg.isNPC = false;
    else
        cfg.isNPC = true;
    end
    
    cfg.cfg_id = _id;
    cfg.id = _id
    
    cfg.ally = basedata.ally;
    cfg.skills = {}
    cfg.passive = {}
    cfg.fix_skills = {}
    cfg.name = basedata.name;
    cfg.lv = lv;
    cfg.isBlock = basedata.isBlock
    cfg.blockBreak = basedata.blockBreak --是否可以被打掉
    if basedata.skin ~= 0 and basedata.skin ~= nil then
        cfg.skinid = basedata.skin;
    end

    if basedata.passive ~= "" and basedata.passive ~= nil then
        -- body
        if string.find(basedata.passive , "|") == nil then
            table.insert( cfg.passive, tonumber(basedata.passive) )
        else

            local src_arr = string.split( basedata.passive , '|' )
            for k,v in pairs(src_arr) do
                table.insert( cfg.passive, tonumber(v) )
            end
        end
    end
    
    if basedata.active ~= "" and basedata.active ~= nil then
        
        if string.find(basedata.active , "|") == nil then
            table.insert( cfg.skills, tonumber(basedata.active) )
        else

            local src_arr = string.split( basedata.active , '|' )
            for k,v in pairs(src_arr) do
                table.insert( cfg.skills, tonumber(v) )
            end
        end
    end

    if basedata.fixed_active ~= "" and basedata.fixed_active ~= nil then
        
        if string.find(basedata.fixed_active , "|") == nil then
            table.insert( cfg.fix_skills, tonumber(basedata.fixed_active) )
        else

            local src_arr = string.split( basedata.fixed_active , '|' )
            for k,v in pairs(src_arr) do
                table.insert( cfg.fix_skills, tonumber(v) )
            end
        end
    end
    
    return cfg;
end

function NpcConfig:getNpcBaseDataWithId( _id , from_unit )
    -- body
    
    local _npc = nil
    if from_unit == true then
        _npc = require("Config.data.Unit");
    else
        _npc = npc
    end
    for k,v in pairs(_npc) do
        if v.id == _id then
            
            --翻译
			--[[v.name=LuaTextTransConfig.instance():getStr(v.name);
            v.npc_desc=LuaTextTransConfig.instance():getStr(v.npc_desc);
            v.npc_info=LuaTextTransConfig.instance():getStr(v.npc_info);
            ]]

            return v;
        end
        
    end
    return nil;

end


return NpcConfig;
