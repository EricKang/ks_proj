local RangeConfig = {
	
}
local print_r = require "3rd/sproto/print_r"


RangeConfig.__index = RangeConfig;

local rangedata = import(".data.Range");

function RangeConfig.instance()
	-- body
	if RangeConfig.__instance == nil then
		RangeConfig.__instance = RangeConfig:New();
	end

	return RangeConfig.__instance;
end

function RangeConfig:New()
	local self = {}; 
    setmetatable(self, RangeConfig); 
    self.max_cfgs = {};
    self.cfgs = {}
    for k,v in pairs(rangedata) do

    	local pos = v.pos;
        local pos_v = {}
        
        local max_x = 0;
        local max_y = 0;

    	for _k,_v in pairs(pos) do
    		
    		local arr = self:split(_v,"|");
    		local _x = tonumber(arr[1])
            local _y = tonumber(arr[2])
            
            table.insert(pos_v,{x = _x, y = _y })
            if _x > max_x then
                max_x = _x;
            end
            if _y > max_y then
                max_y = _y;
            end

    		--print(_v);
    	end
    	--print("range_"..v.id.." : ")
    	--print_r(pos_v);
        self.cfgs["range_"..v.id] = pos_v;
        self.max_cfgs["range_"..v.id] = {x = max_x , y = max_y};
    end
    
    self.cfgs["range_110"] = {  };
    for i=-9,9 do
        for j=-4,4 do
            table.insert( self.cfgs["range_110"],{x = i , y = j} )
        end
    end
    self.cfgs["range_111"] = {  {x=1,y=0},{x=2,y=0},{x=3,y=0},{x=4,y=0},{x=5,y=0},{x=6,y=0},{x=7,y=0},{x=8,y=0},{x=9,y=0}  };--右侧整行
    --self.cfgs["range_131"] = {  {x=1,y=0},{x=2,y=0},{x=3,y=0},{x=4,y=0},{x=5,y=0},{x=6,y=0},{x=7,y=0},{x=8,y=0},{x=9,y=0}  };--上中下
    --111 131
    return self
end

function RangeConfig:getMaxRangWithID(_id)
    
    local cfg = self.max_cfgs["range_".._id];

    if cfg ~= nil then
        return cfg;
    else
        return {x = 0 , y = 0}
    end

end

function RangeConfig:getRangeWithId(isEnemy ,  _id )
	-- body
    if isEnemy == false then
        local tmp = {};
        local cfg = self.cfgs["range_".._id];
        for k,v in pairs(cfg) do
            table.insert( tmp , { x =  v.x , y = v.y } );
        end
        return tmp;
	   --return self.cfgs["range_".._id];
    else
        local tmp = {};
        local cfg = self.cfgs["range_".._id];
        for k,v in pairs(cfg) do
            table.insert( tmp , { x = -1*v.x , y = v.y } );
        end
        return tmp;
    end
end


function RangeConfig:split( str,reps )
    local resultStrList = {}
    string.gsub(str,'[^'..reps..']+',function ( w )
        table.insert(resultStrList,w)
    end)
    return resultStrList
end

return RangeConfig;