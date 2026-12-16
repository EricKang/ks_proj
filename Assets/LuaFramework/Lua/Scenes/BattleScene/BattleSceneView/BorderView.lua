local BorderView = {
}
BorderView.__index = BorderView;

function BorderView:New(pms)
	-- body
	local self = {}; 
    setmetatable(self, BorderView); 

    self.color=Color(1,1,1);
    self.sprite_name="";
    self.rotate=0;
    self.go=nil;
    self.pms = pms
    self.name = pms.name

    return self;
end


function BorderView:Reset(sname,r)
    self.sprite_name=sname;
    self.rotate=r;
end

return BorderView;