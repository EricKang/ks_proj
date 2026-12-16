local WeatherConfig = {}

WeatherConfig.__index = WeatherConfig;
local LuaTextTransConfig = import(".LuaTextTransConfig");
local Weather = import(".data.Weather");


function WeatherConfig:getCfgWithId(_id)

	for k,v in pairs(Weather) do
		if v.id == _id then
		--翻译
		v.name=LuaTextTransConfig.instance():getStr(v.name);
		v.desc=LuaTextTransConfig.instance():getStr(v.desc);

			return v;
		end
	end

	return nil;

end



return WeatherConfig;