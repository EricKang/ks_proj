local Item = {}

Item.__index = Item;

function Item:New( jobj )

	local self = {}; 
    setmetatable(self, Item); 

    self.ItemID = tonumber( jobj["1"] ) ;
    self.Count =  tonumber( jobj["2"] );
    self.Var =  tonumber( jobj["3"] );

    return self; 
end

function Item:DelItem(Count)
	self.Count = self.Count - Count;
end

return Item;