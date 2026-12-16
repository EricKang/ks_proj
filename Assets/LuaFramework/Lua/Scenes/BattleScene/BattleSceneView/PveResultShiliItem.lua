local PveResultShiliItem = {
}
PveResultShiliItem.__index = PveResultShiliItem;



function PveResultShiliItem:New(go)
	-- body
	local self = {}; 
    setmetatable(self, PveResultShiliItem); 

    self.gameObject=go;
    self.transform=go.transform;


	self.Num = self.transform:Find("num"):GetComponent("Text");
	self.name = self.transform:Find("name"):GetComponent("Text");

    return self;
end



function PveResultShiliItem:SetItem(RJ,JD)

    self.name.text = RJ.name;

    if  JD == nil then 
        --TEMPCONTENT
        -- if false then
        local force = GBIns:getShiliWithId(RJ.id)
        if force == nil then    
            self.Num.text = "+0";
            return;
        end

        local expNow = 0;
        local expNow = force.exp;
        local expMax = RJ.RelationItems[#RJ.RelationItems].relation_pt;
        if expNow > expMax then
        
            self.Num.text = "Max";
        
        else
            self.Num.text = "+0";
        end
    
    else 
        self.Num.text = "+" .. (JD.newexp - JD.oldexp);
    end

end

return PveResultShiliItem;