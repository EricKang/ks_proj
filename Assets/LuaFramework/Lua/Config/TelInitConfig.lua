local TelInitConfig = {}


TelInitConfig.__index = TelInitConfig;
local TerInitPos = import(".data.TerInitPos");


function TelInitConfig:getCfgWithId(_id)

	for k,v in pairs(TerInitPos) do
		if v.id == _id then
			return v;
		end
	end

	return nil;

end

return TelInitConfig