local Itemfig = {}



Itemfig.__index = Itemfig;

local buffdata = import(".data.Item");
local LuaTextTransConfig = import(".LuaTextTransConfig");
function Itemfig.instance()
	-- body
	if Itemfig.__instance == nil then
		Itemfig.__instance = Itemfig:New();
	end

	return Itemfig.__instance;
end

function Itemfig:New()
	local self = {}; 
    setmetatable(self, Itemfig); 

	self.cfgs = {}
	self.typeTable = {}
	for k,v in pairs(buffdata) do

				--翻译
				v.name=LuaTextTransConfig.instance():getStr(v.name);
				v.desc=LuaTextTransConfig.instance():getStr(v.desc);

		self.cfgs["item_"..v.id] = v;

		if self.typeTable[tostring(v.type)] == nil then
			self.typeTable[tostring(v.type)] = {}
		end
		table.insert(self.typeTable[tostring(v.type)], v)

		self.cfgs["item_"..v.id].Sale = {};
		if v.sale ~= "" then
			v.sale = string.gsub(v.sale,'{','')
			v.sale = string.gsub(v.sale,'}','')
			local Item = JSToItem(v.sale)
			table.insert( self.cfgs["item_"..v.id].Sale, Item)
		end

		self.cfgs["item_"..v.id].Inners = {};
		if v.inner ~= "" then
			if string.find(v.inner , "}{") == nil then
				v.inner = string.gsub(v.inner,'{','')
				v.inner = string.gsub(v.inner,'}','')
				local Item = JSToItem(v.inner)
				table.insert( self.cfgs["item_"..v.id].Inners, Item)
			else
				local src_arr = string.split( v.inner , '}{' )
				for k2,v2 in pairs(src_arr) do
					v2 = string.gsub(v2,'{','')
					v2 = string.gsub(v2,'}','')
					local Item = JSToItem(v.inner)
					table.insert( self.cfgs["item_"..v.id].Inners, Item)
				end
			end	
		end

		self.cfgs["item_"..v.id].Dressin = {};
		if v.dressin ~= "" then
			if string.find(v.dressin , "}{") == nil then
				v.dressin = string.gsub(v.dressin,'{','')
				v.dressin = string.gsub(v.dressin,'}','')
				local itemStr = string.split( v.dressin , '#' )
				local Item = JSToItem(itemStr[1])
				table.insert(self.cfgs["item_"..v.id].Dressin, Item)
			else
				local src_arr = string.split( v.dressin , '}{' )
				for k2,v2 in pairs(src_arr) do
					v2 = string.gsub(v2,'{','')
					v2 = string.gsub(v2,'}','')
					local itemStr = string.split( v2 , '#' )
					local Item = JSToItem(itemStr[1])
					table.insert(self.cfgs["item_"..v.id].Dressin, Item)
				end
			end		
		end
    end
    return self
end

function Itemfig:getItemsByType(_type)
	return self.typeTable[tostring(_type)] or {}
end

function Itemfig:getItemCfgWithId(id)
	if id == nil then
		return nil
	end
	return self.cfgs["item_"..id];
end

return Itemfig;