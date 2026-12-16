local BattleHeadSkillItem = {
}
BattleHeadSkillItem.__index = BattleHeadSkillItem;

function BattleHeadSkillItem:New(bs,_go)
	-- body
	local self = {}; 
    setmetatable(self, BattleHeadSkillItem); 


    self.gameObject=_go;
    local tr=_go.transform;

  

    self.battleScene=bs;

    return self;
end

function BattleHeadSkillItem:MakeSelected(b)
    
end


return BattleHeadSkillItem;