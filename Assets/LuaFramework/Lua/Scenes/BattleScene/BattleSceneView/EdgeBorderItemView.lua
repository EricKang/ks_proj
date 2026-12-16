local EdgeBorderItemView = {
	isShow=false
}
EdgeBorderItemView.__index = EdgeBorderItemView;

function EdgeBorderItemView:New(_go)
	-- body
	local self = {}; 
    setmetatable(self, EdgeBorderItemView); 

    self.isShow=false;
    self.gameObject=_go;

    return self;
end

function EdgeBorderItemView:show(b)
    self.isShow = b
    -- self.gameObject:SetActive(b)
end


return EdgeBorderItemView;